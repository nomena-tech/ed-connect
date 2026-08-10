'use strict';

const { Router } = require('express');
const { z } = require('zod');
const { validateBody } = require('../middlewares/validate');
const { authMiddleware } = require('../middlewares/auth');
const c = require('../controllers/messageController');

const router = Router();

const messageSchema = z.object({
  content: z.string().min(1),
});

const openSchema = z.object({
  otherUserId: z.string().uuid(),
});

router.get('/', authMiddleware, c.list);
router.get('/unread-count', authMiddleware, c.totalUnread);
router.get('/:id/messages', authMiddleware, c.getMessages);
router.post('/', authMiddleware, validateBody(openSchema), c.openConversation);
router.post(
  '/:id/messages',
  authMiddleware,
  validateBody(messageSchema),
  c.send,
);
router.post('/:id/read', authMiddleware, c.markRead);

module.exports = router;