'use strict';

require('dotenv').config();

// ── Garde-fou sécurité : refuse de démarrer avec les secrets par défaut en prod ──
function requireSecret(name, fallback) {
  const value = process.env[name] || fallback;
  if (process.env.NODE_ENV === 'production' && (!value || value === fallback)) {
    throw new Error(
      `❌ ${name} doit être défini en production (variable d'environnement requise).`,
    );
  }
  return value || fallback;
}

const config = {
  port: Number(process.env.PORT) || 4000,
  env: process.env.NODE_ENV || 'development',
  databaseUrl: process.env.DATABASE_URL,

  jwt: {
    secret: requireSecret('JWT_SECRET', 'dev-secret'),
    expiresIn: process.env.JWT_EXPIRES_IN || '1h',
    refreshSecret: requireSecret('JWT_REFRESH_SECRET', 'dev-refresh-secret'),
    refreshExpiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
  },

  upload: {
    dir: process.env.UPLOAD_DIR || './uploads',
    maxSizeMb: Number(process.env.MAX_FILE_SIZE_MB) || 20,
  },

  cors: {
    origins: (process.env.CORS_ORIGINS || 'http://localhost:3000')
      .split(',')
      .map(s => s.trim()),
  },
};

module.exports = config;