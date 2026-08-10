'use strict';

const bcrypt = require('bcrypt');
const prisma = require('../config/db');
const {
  signAccessToken,
  signRefreshToken,
  verifyRefreshToken,
} = require('../services/tokens');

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

function tokensForUser(user) {
  return {
    token: signAccessToken({ sub: user.id, role: user.role }),
    refreshToken: signRefreshToken({ sub: user.id }),
  };
}

async function register(req, res) {
  const { email, password, firstName, lastName, role, department } = req.body;
  const exists = await prisma.user.findUnique({ where: { email } });
  if (exists) {
    return res.status(409).json({ message: 'Email déjà utilisé.' });
  }
  const hash = await bcrypt.hash(password, 12);
  const user = await prisma.user.create({
    data: { email, password: hash, firstName, lastName, role, department },
    select: PUBLIC_USER,
  });
  return res.status(201).json({ data: { ...tokensForUser(user), user } });
}

async function login(req, res) {
  const { email, password } = req.body;
  const user = await prisma.user.findUnique({ where: { email } });
  if (!user) {
    return res.status(401).json({ message: 'Identifiants invalides.' });
  }
  const ok = await bcrypt.compare(password, user.password);
  if (!ok) {
    return res.status(401).json({ message: 'Identifiants invalides.' });
  }
  const safe = { ...user };
  delete safe.password;
  return res.json({ data: { ...tokensForUser(safe), user: safe } });
}

async function refresh(req, res) {
  const { refreshToken } = req.body;
  try {
    const payload = verifyRefreshToken(refreshToken);
    const user = await prisma.user.findUnique({
      where: { id: payload.sub },
      select: PUBLIC_USER,
    });
    if (!user) {
      return res.status(401).json({ message: 'Utilisateur introuvable.' });
    }
    return res.json({ data: tokensForUser(user) });
  } catch (e) {
    return res.status(401).json({ message: 'Refresh token invalide.' });
  }
}

async function logout(_req, res) {
  // Avec JWT stateless, on renvoie simplement 200. Si on stocke une
  // blacklist, c'est ici qu'on la peuple.
  return res.json({ data: { ok: true } });
}

async function me(req, res) {
  return res.json({ data: req.user });
}

async function updateMe(req, res) {
  const { firstName, lastName, department, bio } = req.body;
  const user = await prisma.user.update({
    where: { id: req.user.id },
    data: { firstName, lastName, department, bio },
    select: PUBLIC_USER,
  });
  return res.json({ data: user });
}

async function changePassword(req, res) {
  const { currentPassword, newPassword } = req.body;
  const user = await prisma.user.findUnique({ where: { id: req.user.id } });
  const ok = await bcrypt.compare(currentPassword, user.password);
  if (!ok) {
    return res.status(400).json({ message: 'Mot de passe actuel incorrect.' });
  }
  const hash = await bcrypt.hash(newPassword, 12);
  await prisma.user.update({
    where: { id: req.user.id },
    data: { password: hash },
  });
  return res.json({ data: { ok: true } });
}

module.exports = {
  register,
  login,
  refresh,
  logout,
  me,
  updateMe,
  changePassword,
};