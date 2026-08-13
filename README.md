# EduConnect — Le pont entre étudiants et enseignants

> Application mobile de mise en relation étudiants–enseignants.
> Flutter (frontend) + Node.js / Express / Prisma / PostgreSQL (backend).

[![CI](https://github.com/educonnect/edu_connect/actions/workflows/ci.yml/badge.svg)](https://github.com/educonnect/edu_connect/actions/workflows/ci.yml)
[![codecov](https://codecov.io/gh/educonnect/edu_connect/branch/main/graph/badge.svg)](https://codecov.io/gh/educonnect/edu_connect)
![Status](https://img.shields.io/badge/status-MVP-blue)
![Flutter](https://img.shields.io/badge/Flutter-3.22+-02569B?logo=flutter)
![Node](https://img.shields.io/badge/Node-18+-339933?logo=node.js)
![Postgres](https://img.shields.io/badge/PostgreSQL-16-336791?logo=postgresql)
![License](https://img.shields.io/github/license/educonnect/edu_connect)
![Last commit](https://img.shields.io/github/last-commit/educonnect/edu_connect)

## Fonctionnalités

- **Authentification** : inscription, login, JWT, rôles (étudiant / enseignant).
- **Questions** : poser, répondre, accepter une réponse, recherche par matière.
- **Messages** : conversations 1-à-1, suivi des messages non lus.
- **Documents** : partage avec viewer PDF intégré, filtrage par catégorie.
- **Annonces** : publication par les enseignants, niveaux de priorité.
- **Rendez-vous** : créneaux internes, confirmation / refus, fiche détaillée.

## Stack technique

| Couche        | Technologie                                                 |
|---------------|-------------------------------------------------------------|
| Frontend      | Flutter 3.22+ · Material 3 · Provider · Clean Architecture  |
| Backend       | Node.js 18 · Express 4 · Prisma 5                           |
| Base de données | PostgreSQL 16                                            |
| Auth          | JWT (access + refresh) · bcrypt                              |
| Validation    | Zod                                                         |
| Sécurité      | Helmet · CORS · express-rate-limit                          |
| Uploads       | Multer (disque, servis statiquement)                         |
| Notifications | flutter_local_notifications (FCM-ready)                     |

## Structure du projet

```
edu_connect/
├── edu_connect_app/    # App Flutter (mobile)
│   ├── lib/
│   │   ├── core/       # Thème, constantes, erreurs, réseau
│   │   ├── domain/     # Entités & contrats (pur)
│   │   ├── data/       # Repositories concrets (API)
│   │   └── presentation/  # Écrans, providers, widgets
│   ├── assets/
│   └── pubspec.yaml
│
├── backend/            # API Node.js
│   ├── src/
│   │   ├── config/
│   │   ├── controllers/
│   │   ├── middlewares/
│   │   ├── routes/
│   │   └── services/
│   └── prisma/
│       ├── schema.prisma
│       └── seed.js
│
└── docs/
    ├── uml/            # PlantUML (cas d'utilisation, classes, séquence)
    └── architecture.md
```

## Installation rapide

### 1. Cloner & installer les dépendances

```bash
git clone <repo>
cd edu_connect

# Backend
cd backend
cp .env.example .env
npm install
npm run db:generate
npm run db:migrate
npm run db:seed
npm run dev

# Frontend (dans un autre terminal)
cd ../edu_connect_app
flutter pub get
flutter run
```

### 2. Variables d'environnement (backend)

Copiez `backend/.env.example` en `backend/.env` et ajustez :

```dotenv
DATABASE_URL="postgresql://educonnect:educonnect@localhost:5432/educonnect"
PORT=4000
JWT_SECRET="votre-secret-fort"
JWT_REFRESH_SECRET="autre-secret-fort"
```

### 3. Comptes de démonstration (après seed)

| Email                       | Rôle       | Mot de passe |
|-----------------------------|-----------|--------------|
| `alice.teacher@edu.io`      | Enseignant | `password123`|
| `bob.teacher@edu.io`        | Enseignant | `password123`|
| `charlie.student@edu.io`    | Étudiant   | `password123`|

## Scripts utiles

| Commande                  | Effet                                              |
|---------------------------|----------------------------------------------------|
| `npm run dev`             | Démarre le backend en mode watch (nodemon)         |
| `npm run db:migrate`      | Applique les migrations Prisma                     |
| `npm run db:seed`         | Insère les données de démo                         |
| `npm run db:studio`       | Ouvre Prisma Studio (GUI d'admin de la DB)         |
| `flutter pub get`         | Installe les dépendances Dart                      |
| `flutter run`             | Compile et lance l'app sur l'émulateur par défaut  |

## Diagrammes UML

- `docs/uml/use-case.puml` — cas d'utilisation (rendu sur plantuml.com).
- `docs/uml/class.puml` — modèle de classes du domaine.
- `docs/uml/sequence-booking.puml` — séquence "réservation d'un RDV".

## 📚 Documentation complémentaire

- [Guide utilisateur](docs/USER_GUIDE.md) — manuel complet pour les étudiants et enseignants
- [Architecture technique](docs/architecture.md) — détails backend/frontend
- [Configuration FCM](docs/FCM_SETUP.md) — activer les notifications push
- [Captures d'écran](docs/SCREENSHOTS.md) — comment générer les screenshots
- [Scénario vidéo](docs/VIDEO_DEMO.md) — storyboard pour la démo

## 🐳 Lancement rapide avec Docker

```bash
# À la racine du projet
docker-compose up -d
# Backend sur http://localhost:4000
# Postgres sur localhost:5432
```

## 🧪 Tests & CI

```bash
# Backend
cd backend && npm test

# Frontend
cd edu_connect_app && flutter test
```

CI configuré via GitHub Actions (`.github/workflows/ci.yml`) : lint + tests à chaque PR.

## Licence

MIT — voir le fichier `LICENSE`.

---

✨ _Conçu avec une vraie direction artistique : palette **indigo / cyan**, typographie **Inter**, grille 4pt et composants Material 3 sur-mesure._ ✨