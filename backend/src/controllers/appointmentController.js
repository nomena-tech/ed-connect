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
  const { status, from, to, teacherId, studentId } = req.query;
  const where = {
    ...(status && { status }),
    ...(teacherId && { teacherId }),
    ...(studentId && { studentId }),
    ...((from || to) && {
      startAt: {
        ...(from && { gte: new Date(from) }),
        ...(to && { lte: new Date(to) }),
      },
    }),
  };
  // Étudiant : ne voit que ses RDV ou ceux de ses enseignants.
  if (req.user.role === 'student') {
    where.OR = [{ studentId: req.user.id }, { studentId: null }];
  }
  const items = await prisma.appointment.findMany({
    where,
    include: {
      teacher: { select: PUBLIC_USER },
      student: { select: PUBLIC_USER },
    },
    orderBy: { startAt: 'asc' },
  });
  return res.json({ data: items });
}

async function getById(req, res) {
  const item = await prisma.appointment.findUnique({
    where: { id: req.params.id },
    include: {
      teacher: { select: PUBLIC_USER },
      student: { select: PUBLIC_USER },
    },
  });
  if (!item) return res.status(404).json({ message: 'RDV introuvable.' });
  return res.json({ data: item });
}

async function create(req, res) {
  const { teacherId, subject, topic, startAt, endAt, location, notes } = req.body;
  const data = {
    teacherId,
    subject,
    topic,
    startAt: new Date(startAt),
    endAt: new Date(endAt),
    location,
    notes,
  };
  // Étudiant : c'est lui qui réserve → studentId = req.user.id
  // Enseignant : crée un créneau → studentId = null
  if (req.user.role === 'student') data.studentId = req.user.id;
  const item = await prisma.appointment.create({
    data,
    include: {
      teacher: { select: PUBLIC_USER },
      student: { select: PUBLIC_USER },
    },
  });
  return res.status(201).json({ data: item });
}

async function updateStatus(req, res) {
  const { status } = req.body;
  const item = await prisma.appointment.update({
    where: { id: req.params.id },
    data: { status },
    include: {
      teacher: { select: PUBLIC_USER },
      student: { select: PUBLIC_USER },
    },
  });
  return res.json({ data: item });
}

async function remove(req, res) {
  await prisma.appointment.delete({ where: { id: req.params.id } });
  return res.status(204).end();
}

module.exports = { list, getById, create, updateStatus, remove };