'use strict';

const path = require('path');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const rateLimit = require('express-rate-limit');

const config = require('./config');
const { ensureUploadDir } = require('./controllers/documentController');

const app = express();

// ── Sécurité & middlewares globaux ─────────────────────────────────────
app.use(helmet());
app.use(
  cors({
    origin: config.cors.origins,
    credentials: true,
  }),
);
app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true }));
app.use(morgan(config.env === 'production' ? 'combined' : 'dev'));

// Limite anti brute-force globale
app.use(
  '/api/',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 500,
    standardHeaders: true,
    legacyHeaders: false,
  }),
);

// Limite stricte sur les routes d'auth (anti brute-force)
app.use(
  '/api/auth/login',
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 10, // 10 tentatives / 15 min par IP
    standardHeaders: true,
    legacyHeaders: false,
  }),
);
app.use(
  '/api/auth/register',
  rateLimit({
    windowMs: 60 * 60 * 1000,
    max: 5, // 5 inscriptions / heure par IP
    standardHeaders: true,
    legacyHeaders: false,
  }),
);

// Servir les fichiers uploadés
app.use('/uploads', express.static(path.resolve(config.upload.dir)));

// ── Health-check ───────────────────────────────────────────────────────
app.get('/api/health', (_req, res) =>
  res.json({ status: 'ok', env: config.env, time: new Date().toISOString() }),
);

// ── Routes ─────────────────────────────────────────────────────────────
app.use('/api/auth', require('./routes/auth'));
app.use('/api/questions', require('./routes/questions'));
app.use('/api/conversations', require('./routes/conversations'));
app.use('/api/documents', require('./routes/documents'));
app.use('/api/announcements', require('./routes/announcements'));
app.use('/api/appointments', require('./routes/appointments'));

// ── 404 + gestionnaire d'erreurs central ──────────────────────────────
app.use((req, res) => {
  res.status(404).json({ message: `Route ${req.method} ${req.url} introuvable.` });
});

app.use((err, _req, res, _next) => {
  // eslint-disable-next-line no-console
  console.error('💥', err);
  const status = err.status || 500;
  res.status(status).json({
    message: err.message || 'Erreur serveur.',
    detail: config.env === 'development' ? err.stack : undefined,
  });
});

// ── Bootstrap ──────────────────────────────────────────────────────────
async function start() {
  await ensureUploadDir();
  app.listen(config.port, () => {
    // eslint-disable-next-line no-console
    console.log(
      `🚀 EduConnect API démarrée sur http://localhost:${config.port} (${config.env})`,
    );
  });
}

if (require.main === module) {
  start().catch(err => {
    // eslint-disable-next-line no-console
    console.error('Impossible de démarrer le serveur :', err);
    process.exit(1);
  });
}

module.exports = app;