# Backend — EduConnect API

API REST Node.js + Express + Prisma + PostgreSQL.

## Démarrage

```bash
cp .env.example .env  # ajuster DATABASE_URL et JWT_SECRET
npm install
npm run db:generate   # génère le client Prisma
npm run db:migrate    # crée les tables en PostgreSQL
npm run db:seed       # insère des données de démo
npm run dev           # démarre le serveur sur :4000
```

## Endpoints

| Méthode | Route                              | Auth | Description                    |
|---------|------------------------------------|------|--------------------------------|
| POST    | `/api/auth/register`               | —    | Inscription                    |
| POST    | `/api/auth/login`                  | —    | Connexion                      |
| POST    | `/api/auth/refresh`                | —    | Renouvelle le token            |
| POST    | `/api/auth/logout`                 | ✅   | Déconnexion                    |
| GET     | `/api/auth/me`                     | ✅   | Profil courant                 |
| PATCH   | `/api/auth/me`                     | ✅   | Modifier profil                |
| POST    | `/api/auth/change-password`        | ✅   | Changer mot de passe           |
| GET     | `/api/questions`                   | ✅   | Liste des questions            |
| POST    | `/api/questions`                   | ✅   | Poser une question             |
| POST    | `/api/questions/:id/answers`       | ✅   | Répondre                       |
| POST    | `/api/questions/:id/answers/:a/accept` | ✅ | Accepter la réponse         |
| GET     | `/api/conversations`               | ✅   | Liste des conversations        |
| POST    | `/api/conversations`               | ✅   | Ouvrir une conversation        |
| POST    | `/api/conversations/:id/messages`  | ✅   | Envoyer un message             |
| GET     | `/api/documents`                   | ✅   | Liste des documents            |
| POST    | `/api/documents`                   | ✅   | Upload (multipart)             |
| GET     | `/api/announcements`               | ✅   | Liste des annonces             |
| POST    | `/api/announcements`               | ✅ * | Créer (* teacher/admin)        |
| GET     | `/api/appointments`                | ✅   | Liste des RDV                  |
| POST    | `/api/appointments`                | ✅   | Réserver ou créer créneau      |
| PATCH   | `/api/appointments/:id/status`     | ✅   | Changer statut                 |

## Stack

- Express 4
- Prisma 5 (PostgreSQL)
- jsonwebtoken
- bcrypt
- Zod (validation)
- Helmet, CORS, express-rate-limit

## Scripts

| Commande               | Description                                |
|------------------------|--------------------------------------------|
| `npm run dev`          | Lance en mode watch                        |
| `npm start`            | Lance en mode production                   |
| `npm run db:generate`  | Génère le client Prisma                    |
| `npm run db:migrate`   | Applique les migrations                    |
| `npm run db:seed`      | Insère des données de démo                 |
| `npm run db:studio`    | Ouvre Prisma Studio                        |
| `npm run lint`         | ESLint                                     |