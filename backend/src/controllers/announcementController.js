'use strict';

const prisma = require('../config/db');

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

async function list(req, res) {
  const { subject, priority, q } = req.query;
  const where = {
    ...(subject && { subject }),
    ...(priority && { priority }),
    ...(q && { title: { contains: q, mode: 'insensitive' } }),
    OR: [
      { expiresAt: null },
      { expiresAt: { gt: new Date() } },
    ],
  };
  const items = await prisma.announcement.findMany({
    where,
    include: { author: { select: PUBLIC_USER } },
    orderBy: [{ priority: 'desc' }, { publishedAt: 'desc' }],
  });
  return res.json({ data: items });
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
  const item = await prisma.announcement.update({
    where: { id: req.params.id },
    data: req.body,
    include: { author: { select: PUBLIC_USER } },
  });
  return res.json({ data: item });
}

async function remove(req, res) {
  await prisma.announcement.delete({ where: { id: req.params.id } });
  return res.status(204).end();
}

module.exports = { list, getById, create, update, remove };