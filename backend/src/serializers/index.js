'use strict';

/**
 * Sélécteurs Prisma partagés entre les contrôleurs.
 * Évite la duplication des blocs `select`/`include` et garantit
 * qu'on n'expose jamais le hash de mot de passe.
 */

// ── Sélection publique d'un utilisateur (jamais de password) ────────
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

// ── Inclusion pour une question (auteur + enseignant + réponses) ───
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

// ── Helper : retire le mot de passe d'un objet user Prisma ──────────
function stripPassword(user) {
  if (!user) return user;
  const { password, ...safe } = user;
  return safe;
}

module.exports = { PUBLIC_USER, QUESTION_INCLUDE, stripPassword };
