'use strict';

const { verifyAccessToken } = require('../services/tokens');
const prisma = require('../config/db');

/**
 * Middleware d'authentification : vérifie le JWT et hydrate req.user.
 * Réponse 401 si le token est absent/invalide.
 */
async function authMiddleware(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res.status(401).json({ message: 'Token manquant.' });
  }

  try {
    const payload = verifyAccessToken(token);
    const user = await prisma.user.findUnique({
      where: { id: payload.sub },
      select: {
        id: true,
        email: true,
        firstName: true,
        lastName: true,
        role: true,
        avatarUrl: true,
        department: true,
        bio: true,
        createdAt: true,
      },
    });
    if (!user) {
      return res.status(401).json({ message: 'Utilisateur introuvable.' });
    }
    req.user = user;
    next();
  } catch (err) {
    return res
      .status(401)
      .json({ message: 'Token invalide ou expiré.', detail: err.message });
  }
}

/**
 * Middleware de rôle : limite l'accès aux rôles autorisés.
 *   router.delete('/x', authMiddleware, requireRole('teacher', 'admin'), ...)
 */
function requireRole(...roles) {
  return (req, res, next) => {
    if (!req.user) return res.status(401).json({ message: 'Non authentifié.' });
    if (!roles.includes(req.user.role)) {
      return res.status(403).json({ message: 'Accès refusé.' });
    }
    next();
  };
}

module.exports = { authMiddleware, requireRole };