'use strict';

const { Router } = require('express');
const { z } = require('zod');
const multer = require('multer');
const path = require('path');
const { v4: uuid } = require('uuid');

const config = require('../config');
const { validateBody } = require('../middlewares/validate');
const { authMiddleware, requireRole } = require('../middlewares/auth');
const c = require('../controllers/announcementController');

const router = Router();

const createSchema = z.object({
  title: z.string().min(3).max(200),
  content: z.string().min(3),
  subject: z.string().min(1),
  priority: z
    .enum(['low', 'normal', 'high', 'urgent'])
    .default('normal'),
  expiresAt: z.string().datetime().optional(),
});

const updateSchema = z.object({
  title: z.string().min(3).max(200).optional(),
  content: z.string().min(3).optional(),
  priority: z.enum(['low', 'normal', 'high', 'urgent']).optional(),
});

router.get('/', authMiddleware, c.list);
router.get('/:id', authMiddleware, c.getById);
router.post(
  '/',
  authMiddleware,
  requireRole('teacher', 'admin'),
  validateBody(createSchema),
  c.create,
);
router.patch(
  '/:id',
  authMiddleware,
  requireRole('teacher', 'admin'),
  validateBody(updateSchema),
  c.update,
);
router.delete('/:id', authMiddleware, requireRole('teacher', 'admin'), c.remove);

module.exports = router;