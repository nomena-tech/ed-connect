'use strict';

const path = require('path');
const fs = require('fs/promises');
const prisma = require('../config/db');
const config = require('../config');
const { PUBLIC_USER } = require('../serializers');

async function ensureUploadDir() {
  await fs.mkdir(config.upload.dir, { recursive: true });
}

async function list(req, res) {
  const { subject, category, q, page = 1, pageSize = 20 } = req.query;
  const pageNum = Math.max(1, Number(page) || 1);
  const size = Math.min(100, Math.max(1, Number(pageSize) || 20));
  const where = {
    ...(subject && { subject }),
    ...(category && { category }),
    ...(q && { title: { contains: q, mode: 'insensitive' } }),
  };
  const [items, total] = await Promise.all([
    prisma.sharedDocument.findMany({
      where,
      include: { uploader: { select: PUBLIC_USER } },
      orderBy: { uploadedAt: 'desc' },
      take: size,
      skip: (pageNum - 1) * size,
    }),
    prisma.sharedDocument.count({ where }),
  ]);
  return res.json({ data: items, pagination: { page: pageNum, pageSize: size, total } });
}

async function getById(req, res) {
  const item = await prisma.sharedDocument.findUnique({
    where: { id: req.params.id },
    include: { uploader: { select: PUBLIC_USER } },
  });
  if (!item) return res.status(404).json({ message: 'Document introuvable.' });
  return res.json({ data: item });
}

async function upload(req, res) {
  if (!req.file) {
    return res.status(400).json({ message: 'Fichier manquant.' });
  }
  const { title, description, category, subject } = req.body;
  const fileUrl = `/uploads/${req.file.filename}`;
  const item = await prisma.sharedDocument.create({
    data: {
      title,
      description,
      category,
      subject,
      fileUrl,
      fileSizeBytes: req.file.size,
      fileType: req.file.mimetype.split('/').pop() || 'pdf',
      uploaderId: req.user.id,
    },
    include: { uploader: { select: PUBLIC_USER } },
  });
  return res.status(201).json({ data: item });
}

async function remove(req, res) {
  const item = await prisma.sharedDocument.findUnique({
    where: { id: req.params.id },
  });
  if (item) {
    const filePath = path.join(config.upload.dir, path.basename(item.fileUrl));
    fs.unlink(filePath).catch(() => {});
  }
  await prisma.sharedDocument.delete({ where: { id: req.params.id } });
  return res.status(204).end();
}

module.exports = { list, getById, upload, remove, ensureUploadDir };