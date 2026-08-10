# Architecture technique — EduConnect

```
┌─────────────────────┐    HTTP/JSON + JWT     ┌─────────────────────┐    SQL     ┌─────────────────────┐
│   Flutter (mobile)  │ ◀────────────────────▶ │   Express + Prisma  │ ◀────────▶ │   PostgreSQL 16     │
│                     │                       │                     │            │                     │
│  Provider state     │                       │  Controllers        │            │  Tables : User,     │
│  Clean architecture │                       │  Middlewares JWT    │            │  Question, Answer,  │
│  Material 3 theme   │                       │  Validation Zod     │            │  Document, …        │
└─────────────────────┘                       └─────────────────────┘            └─────────────────────┘
         ▲
         │ FCM (optionnel)
         ▼
   Notifications push
```

## Frontend — Flutter

- **Architecture** : Clean Architecture (domain / data / presentation).
- **État** : `provider` + `ChangeNotifier` (léger, suffit pour la taille du projet).
- **Navigation** : `Navigator 2.0` + `NavigationBar` Material 3.
- **Stockage** : `flutter_secure_storage` (Keychain / EncryptedSharedPrefs).
- **Notifications** : `flutter_local_notifications` (fallback local).

## Backend — Node.js

- **Framework** : Express 4.
- **ORM** : Prisma 5 (PostgreSQL).
- **Auth** : JWT access (1h) + refresh (7d), hash bcrypt.
- **Validation** : Zod sur chaque entrée.
- **Uploads** : Multer sur disque (`/uploads`), statique exposé.
- **Sécurité** : Helmet, CORS restrictif, rate-limit 500 req/15min.

## Modèle de données (vue d'ensemble)

| Table            | Rôle                                            |
|------------------|-------------------------------------------------|
| `User`           | Comptes (student, teacher, admin)               |
| `Question`       | Questions posées par un étudiant                |
| `Answer`         | Réponses d'un enseignant (ou d'un pair)         |
| `Conversation`   | Fil de discussion 1-à-1                         |
| `Message`        | Message d'une conversation                      |
| `SharedDocument` | Document partagé (PDF, docx, image…)            |
| `Announcement`   | Annonce émanant d'un enseignant                 |
| `Appointment`    | Créneau de rendez-vous étudiant ↔ enseignant    |

## Flux d'authentification

1. **Login** (`POST /api/auth/login`) → `accessToken` + `refreshToken` + `user`.
2. L'app stocke le token via `flutter_secure_storage`.
3. À chaque appel API, `Authorization: Bearer <accessToken>`.
4. **401** → l'app déconnecte l'utilisateur (le refresh n'est pas automatique dans le MVP).

## Sécurité

- Mots de passe hashés en bcrypt (cost 12).
- JWT signés avec secrets forts (variables d'env).
- CORS limité aux origines déclarées.
- Helmet active les en-têtes HTTP de sécurité.
- Les routes admin sont protégées par `requireRole('admin')`.
- Rate-limit global anti DoS.