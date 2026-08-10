'use strict';

const path = require('path');
const fs = require('fs/promises');
const prisma = require('../config/db');
const config = require('../config');

const PUBLIC_USER = {
  id: true,
  email: true,
  firstName: true,
  lastName: true,
  role: true,
  avatarUrl: true,
  department: true,
  bio: true,
  createdAt: true,
};

async function ensureUploadDir() {
  await fs.mkdir(config.upload.dir, { recursive: true });
}

async function list(req, res) {
  const { subject, category, q } = req.query;
  const where = {
    ...(subject && { subject }),
    ...(category && { category }),
    ...(q && { title: { contains: q, mode: 'insensitive' } }),
  };
  const items = await prisma.sharedDocument.findMany({
    where,
    include: { uploader: { select: PUBLIC_USER } },
    orderBy: { uploadedAt: 'desc' },
  });
  return res.json({ data: items });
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