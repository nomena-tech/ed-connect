'use strict';

const { Router } = require('express');
const { z } = require('zod');
const { validateBody } = require('../middlewares/validate');
const { authMiddleware } = require('../middlewares/auth');
const c = require('../controllers/authController');

const router = Router();

const registerSchema = z.object({
  email: z.string().email(),
  password: z.string().min(6),
  firstName: z.string().min(1),
  lastName: z.string().min(1),
  role: z.enum(['student', 'teacher']).default('student'),
  department: z.string().optional(),
});

const loginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(1),
});

const refreshSchema = z.object({
  refreshToken: z.string().min(1),
});

const updateMeSchema = z.object({
  firstName: z.string().min(1).optional(),
  lastName: z.string().min(1).optional(),
  department: z.string().optional(),
  bio: z.string().max(500).optional(),
});

const changePasswordSchema = z.object({
  currentPassword: z.string().min(1),
  newPassword: z.string().min(6),
});

router.post('/register', validateBody(registerSchema), c.register);
router.post('/login', validateBody(loginSchema), c.login);
router.post('/refresh', validateBody(refreshSchema), c.refresh);
router.post('/logout', authMiddleware, c.logout);
router.get('/me', authMiddleware, c.me);
router.patch(
  '/me',
  authMiddleware,
  validateBody(updateMeSchema),
  c.updateMe,
);
router.post(
  '/change-password',
  authMiddleware,
  validateBody(changePasswordSchema),
  c.changePassword,
);

module.exports = router;