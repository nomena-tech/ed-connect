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
  const conversations = await prisma.conversation.findMany({
    where: { OR: [{ userAId: req.user.id }, { userBId: req.user.id }] },
    include: {
      userA: { select: PUBLIC_USER },
      userB: { select: PUBLIC_USER },
      messages: {
        orderBy: { sentAt: 'desc' },
        take: 1,
        include: {
          sender: { select: PUBLIC_USER },
        },
      },
    },
    orderBy: { updatedAt: 'desc' },
  });

  const result = conversations.map(c => {
    const other = c.userAId === req.user.id ? c.userB : c.userA;
    const last = c.messages[0] || null;
    const unread = c.messages.filter(
      m => m.senderId !== req.user.id && !m.read,
    ).length;
    return {
      id: c.id,
      otherUser: other,
      lastMessage: last,
      unreadCount: unread,
      updatedAt: c.updatedAt,
    };
  });
  return res.json({ data: result });
}

async function getMessages(req, res) {
  const { id } = req.params;
  const conv = await prisma.conversation.findUnique({ where: { id } });
  if (!conv || (conv.userAId !== req.user.id && conv.userBId !== req.user.id)) {
    return res.status(404).json({ message: 'Conversation introuvable.' });
  }
  const messages = await prisma.message.findMany({
    where: { conversationId: id },
    include: { sender: { select: PUBLIC_USER } },
    orderBy: { sentAt: 'asc' },
  });
  return res.json({ data: messages });
}

async function send(req, res) {
  const { id } = req.params;
  const { content } = req.body;
  const conv = await prisma.conversation.findUnique({ where: { id } });
  if (!conv || (conv.userAId !== req.user.id && conv.userBId !== req.user.id)) {
    return res.status(404).json({ message: 'Conversation introuvable.' });
  }
  const message = await prisma.message.create({
    data: { content, senderId: req.user.id, conversationId: id },
    include: { sender: { select: PUBLIC_USER } },
  });
  await prisma.conversation.update({
    where: { id },
    data: { updatedAt: new Date() },
  });
  return res.status(201).json({ data: message });
}

async function openConversation(req, res) {
  const { otherUserId } = req.body;
  if (otherUserId === req.user.id) {
    return res.status(400).json({ message: 'Destinataire invalide.' });
  }
  // Crée ou récupère la conversation entre les deux utilisateurs.
  const [a, b] = [req.user.id, otherUserId].sort();
  const conv = await prisma.conversation.upsert({
    where: { userAId_userBId: { userAId: a, userBId: b } },
    create: { userAId: a, userBId: b },
    update: {},
  });
  const fresh = await prisma.conversation.findUnique({
    where: { id: conv.id },
    include: {
      userA: { select: PUBLIC_USER },
      userB: { select: PUBLIC_USER },
    },
  });
  const other = fresh.userAId === req.user.id ? fresh.userB : fresh.userA;
  return res.status(201).json({
    data: {
      id: fresh.id,
      otherUser: other,
      lastMessage: null,
      unreadCount: 0,
      updatedAt: fresh.updatedAt,
    },
  });
}

async function markRead(req, res) {
  await prisma.message.updateMany({
    where: {
      conversationId: req.params.id,
      senderId: { not: req.user.id },
      read: false,
    },
    data: { read: true },
  });
  return res.json({ data: { ok: true } });
}

async function totalUnread(req, res) {
  const convs = await prisma.conversation.findMany({
    where: { OR: [{ userAId: req.user.id }, { userBId: req.user.id }] },
    select: { id: true },
  });
  const ids = convs.map(c => c.id);
  const count = await prisma.message.count({
    where: { conversationId: { in: ids }, read: false, senderId: { not: req.user.id } },
  });
  return res.json({ data: count });
}

module.exports = {
  list,
  getMessages,
  send,
  openConversation,
  markRead,
  totalUnread,
};