'use strict';

const { Router } = require('express');
const multer = require('multer');
const path = require('path');
const { v4: uuid } = require('uuid');

const config = require('../config');
const { authMiddleware, requireRole } = require('../middlewares/auth');
const c = require('../controllers/documentController');

const router = Router();

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => {
    cb(null, config.upload.dir);
  },
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname);
    cb(null, `${uuid()}${ext}`);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: config.upload.maxSizeMb * 1024 * 1024 },
  fileFilter: (_req, file, cb) => {
    // Autorise PDF, images, Office.
    const allowed = /\.(pdf|png|jpe?g|webp|docx?|pptx?|xlsx?|txt)$/i;
    if (allowed.test(path.extname(file.originalname))) cb(null, true);
    else cb(new Error('Type de fichier non supporté.'));
  },
});

router.get('/', authMiddleware, c.list);
router.get('/:id', authMiddleware, c.getById);
// 🔒 Upload réservé aux enseignants et admins
router.post(
  '/',
  authMiddleware,
  requireRole('teacher', 'admin'),
  upload.single('file'),
  c.upload,
);
router.delete('/:id', authMiddleware, c.remove);

module.exports = router;