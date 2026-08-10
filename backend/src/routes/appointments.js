'use strict';

const { Router } = require('express');
const { z } = require('zod');
const { validateBody } = require('../middlewares/validate');
const { authMiddleware } = require('../middlewares/auth');
const c = require('../controllers/appointmentController');

const router = Router();

const createSchema = z.object({
  teacherId: z.string().uuid(),
  subject: z.string().min(1),
  topic: z.string().optional(),
  startAt: z.string().datetime(),
  endAt: z.string().datetime(),
  location: z.string().optional(),
  notes: z.string().optional(),
});

const statusSchema = z.object({
  status: z.enum([
    'pending',
    'confirmed',
    'declined',
    'cancelled',
    'completed',
  ]),
});

router.get('/', authMiddleware, c.list);
router.get('/:id', authMiddleware, c.getById);
router.post(
  '/',
  authMiddleware,
  validateBody(createSchema),
  c.create,
);
router.patch(
  '/:id/status',
  authMiddleware,
  validateBody(statusSchema),
  c.updateStatus,
);
router.delete('/:id', authMiddleware, c.remove);

module.exports = router;