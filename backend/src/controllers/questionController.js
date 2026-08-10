'use strict';

const prisma = require('../config/db');

const QUESTION_INCLUDE = {
  author: {
    select: {
      id: true,
      firstName: true,
      lastName: true,
      role: true,
      avatarUrl: true,
      department: true,
      createdAt: true,
      email: true,
    },
  },
  teacher: {
    select: {
      id: true,
      firstName: true,
      lastName: true,
      role: true,
      avatarUrl: true,
      department: true,
      createdAt: true,
      email: true,
    },
  },
  answers: {
    include: {
      author: {
        select: {
          id: true,
          firstName: true,
          lastName: true,
          role: true,
          avatarUrl: true,
          department: true,
          createdAt: true,
          email: true,
        },
      },
    },
  },
};

async function list(req, res) {
  const { subject, status, q, authorId, teacherId, page = 1 } = req.query;
  const pageNum = Math.max(1, Number(page) || 1);
  const where = {
    ...(subject && { subject }),
    ...(status && { status }),
    ...(authorId && { authorId }),
    ...(teacherId && { teacherId }),
    ...(q && { title: { contains: q, mode: 'insensitive' } }),
  };
  const items = await prisma.question.findMany({
    where,
    include: QUESTION_INCLUDE,
    orderBy: { createdAt: 'desc' },
    take: 20,
    skip: (pageNum - 1) * 20,
  });
  return res.json({ data: items });
}

async function getById(req, res) {
  const item = await prisma.question.findUnique({
    where: { id: req.params.id },
    include: QUESTION_INCLUDE,
  });
  if (!item) return res.status(404).json({ message: 'Question introuvable.' });
  // Incrémente le compteur de vues (fire-and-forget)
  prisma.question
    .update({ where: { id: item.id }, data: { views: { increment: 1 } } })
    .catch(() => {});
  return res.json({ data: item });
}

async function create(req, res) {
  const { title, content, subject, teacherId } = req.body;
  const item = await prisma.question.create({
    data: { title, content, subject, teacherId, authorId: req.user.id },
    include: QUESTION_INCLUDE,
  });
  return res.status(201).json({ data: item });
}

async function update(req, res) {
  const item = await prisma.question.update({
    where: { id: req.params.id },
    data: req.body,
    include: QUESTION_INCLUDE,
  });
  return res.json({ data: item });
}

async function remove(req, res) {
  await prisma.question.delete({ where: { id: req.params.id } });
  return res.status(204).end();
}

async function addAnswer(req, res) {
  const { content } = req.body;
  const answer = await prisma.answer.create({
    data: { content, questionId: req.params.id, authorId: req.user.id },
    include: {
      author: {
        select: {
          id: true,
          firstName: true,
          lastName: true,
          role: true,
          avatarUrl: true,
          department: true,
          createdAt: true,
          email: true,
        },
      },
    },
  });
  // Si la question était ouverte et qu'un enseignant répond → on la ferme (answered)
  await prisma.question.update({
    where: { id: req.params.id },
    data: { status: 'answered' },
  });
  return res.status(201).json({ data: answer });
}

async function acceptAnswer(req, res) {
  const question = await prisma.question.findUnique({
    where: { id: req.params.id },
  });
  if (!question || question.authorId !== req.user.id) {
    return res
      .status(403)
      .json({ message: 'Seul l\'auteur peut accepter une réponse.' });
  }
  await prisma.answer.updateMany({
    where: { questionId: req.params.id },
    data: { accepted: false },
  });
  const answer = await prisma.answer.update({
    where: { id: req.params.answerId },
    data: { accepted: true },
  });
  return res.json({ data: answer });
}

module.exports = { list, getById, create, update, remove, addAnswer, acceptAnswer };