'use strict';

const prisma = require('../config/db');
const { PUBLIC_USER } = require('../serializers');

async function list(req, res) {
  const { status, from, to, teacherId, studentId, page = 1, pageSize = 20 } = req.query;
  const pageNum = Math.max(1, Number(page) || 1);
  const size = Math.min(100, Math.max(1, Number(pageSize) || 20));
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
  const [items, total] = await Promise.all([
    prisma.appointment.findMany({
      where,
      include: {
        teacher: { select: PUBLIC_USER },
        student: { select: PUBLIC_USER },
      },
      orderBy: { startAt: 'asc' },
      take: size,
      skip: (pageNum - 1) * size,
    }),
    prisma.appointment.count({ where }),
  ]);
  return res.json({ data: items, pagination: { page: pageNum, pageSize: size, total } });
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
  const start = new Date(startAt);
  const end = new Date(endAt);

  // ── Validation des dates ─────────────────────────────────────
  if (Number.isNaN(start.getTime()) || Number.isNaN(end.getTime())) {
    return res.status(400).json({ message: 'Dates invalides.' });
  }
  if (end <= start) {
    return res.status(400).json({ message: 'La fin doit être après le début.' });
  }

  // ── Vérification de conflit de créneau ─────────────────────
  // Chevauchement : existing.start < new.end AND existing.end > new.start
  const conflict = await prisma.appointment.findFirst({
    where: {
      teacherId,
      status: { not: 'cancelled' },
      startAt: { lt: end },
      endAt: { gt: start },
    },
    select: { id: true, startAt: true, endAt: true },
  });
  if (conflict) {
    return res.status(409).json({
      message: 'Créneau déjà réservé pour cet enseignant.',
      conflict: { id: conflict.id, startAt: conflict.startAt, endAt: conflict.endAt },
    });
  }

  const data = {
    teacherId,
    subject,
    topic,
    startAt: start,
    endAt: end,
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