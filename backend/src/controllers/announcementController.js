'use strict';

const prisma = require('../config/db');
const { PUBLIC_USER } = require('../serializers');

async function list(req, res) {
  const { subject, priority, q, page = 1, pageSize = 20 } = req.query;
  const pageNum = Math.max(1, Number(page) || 1);
  const size = Math.min(100, Math.max(1, Number(pageSize) || 20));
  const where = {
    ...(subject && { subject }),
    ...(priority && { priority }),
    ...(q && { title: { contains: q, mode: 'insensitive' } }),
    OR: [
      { expiresAt: null },
      { expiresAt: { gt: new Date() } },
    ],
  };
  const [items, total] = await Promise.all([
    prisma.announcement.findMany({
      where,
      include: { author: { select: PUBLIC_USER } },
      orderBy: [{ publishedAt: 'desc' }],
      take: size,
      skip: (pageNum - 1) * size,
    }),
    prisma.announcement.count({ where }),
  ]);
  return res.json({ data: items, pagination: { page: pageNum, pageSize: size, total } });
}

async function getById(req, res) {
  const item = await prisma.announcement.findUnique({
    where: { id: req.params.id },
    include: { author: { select: PUBLIC_USER } },
  });
  if (!item) return res.status(404).json({ message: 'Annonce introuvable.' });
  return res.json({ data: item });
}

async function create(req, res) {
  const { title, content, subject, priority, expiresAt } = req.body;
  const item = await prisma.announcement.create({
    data: {
      title,
      content,
      subject,
      priority,
      expiresAt: expiresAt ? new Date(expiresAt) : null,
      authorId: req.user.id,
    },
    include: { author: { select: PUBLIC_USER } },
  });
  return res.status(201).json({ data: item });
}

async function update(req, res) {
  // Whitelist des champs modifiables (sécurité)
  const allowed = ['title', 'content', 'subject', 'priority', 'expiresAt'];
  const data = {};
  for (const key of allowed) {
    if (req.body[key] !== undefined) {
      data[key] = key === 'expiresAt' && req.body[key]
        ? new Date(req.body[key])
        : req.body[key];
    }
  }
  const item = await prisma.announcement.update({
    where: { id: req.params.id },
    data,
    include: { author: { select: PUBLIC_USER } },
  });
  return res.json({ data: item });
}

async function remove(req, res) {
  await prisma.announcement.delete({ where: { id: req.params.id } });
  return res.status(204).end();
}

module.exports = { list, getById, create, update, remove };