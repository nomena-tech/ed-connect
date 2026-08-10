'use strict';

const { Router } = require('express');
const { z } = require('zod');
const { validateBody } = require('../middlewares/validate');
const { authMiddleware } = require('../middlewares/auth');
const c = require('../controllers/questionController');

const router = Router();

const createSchema = z.object({
  title: z.string().min(5).max(200),
  content: z.string().min(10),
  subject: z.string().min(1),
  teacherId: z.string().uuid().optional(),
});

const updateSchema = z.object({
  title: z.string().min(5).max(200).optional(),
  content: z.string().min(10).optional(),
});

const answerSchema = z.object({
  content: z.string().min(1),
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
  '/:id',
  authMiddleware,
  validateBody(updateSchema),
  c.update,
);
router.delete('/:id', authMiddleware, c.remove);
router.post(
  '/:id/answers',
  authMiddleware,
  validateBody(answerSchema),
  c.addAnswer,
);
router.post('/:id/answers/:answerId/accept', authMiddleware, c.acceptAnswer);

module.exports = router;