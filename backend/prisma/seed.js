'use strict';

/**
 * Seed initial : crée quelques utilisateurs, questions, annonces pour
 * faciliter le développement et les démos.
 *
 *   npm run db:seed
 */

const bcrypt = require('bcrypt');
const prisma = require('../src/config/db');

async function main() {
  // ── Utilisateurs ───────────────────────────────────────────────────
  const passwordHash = await bcrypt.hash('password123', 12);

  const teacher = await prisma.user.upsert({
    where: { email: 'alice.teacher@edu.io' },
    update: {},
    create: {
      email: 'alice.teacher@edu.io',
      password: passwordHash,
      firstName: 'Alice',
      lastName: 'Martin',
      role: 'teacher',
      department: 'Informatique',
      bio: 'Professeure d\'algorithmique et structures de données.',
    },
  });

  const teacher2 = await prisma.user.upsert({
    where: { email: 'bob.teacher@edu.io' },
    update: {},
    create: {
      email: 'bob.teacher@edu.io',
      password: passwordHash,
      firstName: 'Bob',
      lastName: 'Durand',
      role: 'teacher',
      department: 'Mathématiques',
    },
  });

  const student = await prisma.user.upsert({
    where: { email: 'charlie.student@edu.io' },
    update: {},
    create: {
      email: 'charlie.student@edu.io',
      password: passwordHash,
      firstName: 'Charlie',
      lastName: 'Durand',
      role: 'student',
      department: 'L2 Informatique',
    },
  });

  // ── Annonces ───────────────────────────────────────────────────────
  await prisma.announcement.create({
    data: {
      title: 'Examen d\'algorithmique reporté',
      content:
        'L\'examen initialement prévu lundi est reporté à vendredi 14h, salle B204.',
      subject: 'Informatique',
      priority: 'high',
      authorId: teacher.id,
    },
  });
  await prisma.announcement.create({
    data: {
      title: 'Nouveau cours en ligne disponible',
      content: 'Le chapitre 5 sur les graphes est en ligne. Bon visionnage !',
      subject: 'Informatique',
      priority: 'normal',
      authorId: teacher.id,
    },
  });

  // ── Question + réponse ─────────────────────────────────────────────
  const question = await prisma.question.create({
    data: {
      title: 'Quelle est la complexité d\'un DFS sur un graphe de n sommets ?',
      content:
        'Je n\'arrive pas à retrouver la formule exacte. Quelqu\'un peut-il m\'aider ?',
      subject: 'Informatique',
      authorId: student.id,
      teacherId: teacher.id,
    },
  });
  await prisma.answer.create({
    data: {
      questionId: question.id,
      authorId: teacher.id,
      content:
        'O(n + m) où n est le nombre de sommets et m le nombre d\'arêtes.',
      accepted: true,
    },
  });
  await prisma.question.create({
    data: {
      title: 'Comment calculer une intégrale par parties ?',
      content: 'Je bloque sur ∫ x·e^x dx, une piste ?',
      subject: 'Maths',
      authorId: student.id,
      teacherId: teacher2.id,
    },
  });

  // ── Document partagé ───────────────────────────────────────────────
  await prisma.sharedDocument.create({
    data: {
      title: 'CM5 — Les graphes (PDF)',
      category: 'course',
      subject: 'Informatique',
      fileUrl: '/uploads/sample.pdf',
      fileSizeBytes: 1024 * 420,
      fileType: 'pdf',
      uploaderId: teacher.id,
    },
  });

  // ── Conversation + messages ────────────────────────────────────────
  const conversation = await prisma.conversation.create({
    data: {
      userAId: student.id,
      userBId: teacher.id,
    },
  });
  await prisma.message.createMany({
    data: [
      {
        conversationId: conversation.id,
        senderId: student.id,
        content: 'Bonjour Madame, est-ce que vous auriez du temps pour réviser ?',
      },
      {
        conversationId: conversation.id,
        senderId: teacher.id,
        content: 'Bien sûr, je peux vous proposer jeudi à 14h.',
        read: true,
      },
    ],
  });

  // ── Rendez-vous ───────────────────────────────────────────────────
  await prisma.appointment.create({
    data: {
      teacherId: teacher.id,
      studentId: student.id,
      subject: 'Révision algorithmique',
      topic: 'Complexité, parcours de graphes',
      startAt: new Date(Date.now() + 3 * 24 * 3600 * 1000),
      endAt: new Date(Date.now() + 3 * 24 * 3600 * 1000 + 30 * 60 * 1000),
      location: 'Bureau B204',
      status: 'confirmed',
    },
  });

  console.log('✅ Seed terminé.');
}

main()
  .catch(err => {
    console.error(err);
    process.exit(1);
  })
  .finally(() => prisma.$disconnect());