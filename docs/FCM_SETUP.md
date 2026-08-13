# 🔔 Configuration Firebase Cloud Messaging (FCM)

> Ce guide explique comment activer les **notifications push** dans EduConnect.

---

## 🎯 Vue d'ensemble

FCM (Firebase Cloud Messaging) permet d'envoyer des notifications push à l'app, **même quand elle est fermée**.

### Cas d'usage activés

| Événement | Destinataire | Type de notif |
|-----------|--------------|---------------|
| Nouvelle réponse à ta question | Auteur de la question | Push |
| Nouveau message reçu | Destinataire du message | Push |
| Réponse acceptée | Auteur de la réponse | Push |
| RDV confirmé / refusé | Étudiant | Push |
| Nouvelle annonce (urgent) | Tous les utilisateurs de la matière | Push |

---

## 📋 Prérequis

- Un compte Google (Gmail)
- ~30 minutes pour la configuration initiale

---

## 🚀 Étape 1 — Créer le projet Firebase

1. Va sur https://console.firebase.google.com/
2. Clique sur **"Ajouter un projet"**
3. Nom du projet : `edu-connect` (ou ce que tu veux)
4. Désactive Google Analytics si tu n'en as pas besoin
5. **Créer le projet**

---

## 📱 Étape 2 — Ajouter une app Android

1. Dans la console Firebase, clique sur l'icône **Android**
2. **Android package name** : `com.educonnect.app` (ou ton package — vérifie dans `android/app/build.gradle`)
3. **App nickname** : `EduConnect`
4. **Debug signing certificate** : optionnel
5. **Enregistrer l'app**
6. **Télécharger `google-services.json`**
7. Placer le fichier dans `edu_connect_app/android/app/google-services.json`

### Modifier `android/build.gradle`

```gradle
buildscript {
  dependencies {
    // ... autres deps
    classpath 'com.google.gms:google-services:4.4.0'
  }
}
```

### Modifier `android/app/build.gradle`

```gradle
plugins {
  id "com.android.application"
  id "kotlin-android"
  // Ajouter cette ligne :
  id "com.google.gms.google-services"
}

dependencies {
  // ... autres deps
}
```

---

## 🍎 Étape 3 — Ajouter une app iOS (optionnel)

1. Dans la console Firebase, clique sur l'icône **iOS**
2. **Bundle ID** : `com.educonnect.app` (vérifie dans Xcode)
3. **Enregistrer l'app**
4. **Télécharger `GoogleService-Info.plist`**
5. Placer dans `ios/Runner/GoogleService-Info.plist`

---

## 📦 Étape 4 — Ajouter les dépendances Flutter

### Modifier `pubspec.yaml`

```yaml
dependencies:
  # ... existant
  firebase_core: ^3.6.0
  firebase_messaging: ^15.1.3
```

Puis :

```bash
cd edu_connect_app
flutter pub get
```

### Initialiser Firebase dans `lib/main.dart`

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'firebase_options.dart'; // généré par flutterfire configure

Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  // Traiter les notifs reçues en background
  print('Background message: ${message.notification?.title}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  // ... reste de l'init
  runApp(const EduConnectApp());
}
```

### Générer `firebase_options.dart`

```bash
# Installer FlutterFire CLI
dart pub global activate flutterfire_cli

# Configurer
cd edu_connect_app
flutterfire configure
```

---

## 🛠️ Étape 5 — Backend : envoyer des notifications

### Installer Firebase Admin SDK

```bash
cd backend
npm install firebase-admin
```

### Créer un compte de service

1. Console Firebase → **Paramètres du projet** → **Comptes de service**
2. **Générer une nouvelle clé privée**
3. Sauvegarder le fichier JSON dans `backend/firebase-service-account.json`
4. Ajouter à `.gitignore` !

### Créer le service FCM

`backend/src/services/fcm.js` :

```js
'use strict';

const admin = require('firebase-admin');
const path = require('path');

let initialized = false;

function init() {
  if (initialized) return;
  try {
    const serviceAccount = require(path.resolve(
      process.env.FCM_SERVICE_ACCOUNT_PATH ||
        './firebase-service-account.json',
    ));
    admin.initializeApp({
      credential: admin.credential.cert(serviceAccount),
    });
    initialized = true;
  } catch (err) {
    console.warn('⚠️ FCM non initialisé :', err.message);
  }
}

/**
 * Envoie une notification push à un ou plusieurs tokens.
 * @param {string|string[]} tokens
 * @param {string} title
 * @param {string} body
 * @param {object} [data] - données additionnelles
 */
async function sendToTokens(tokens, title, body, data = {}) {
  if (!initialized) init();
  if (!initialized) {
    console.warn('FCM désactivé, notification ignorée :', title);
    return;
  }
  const list = Array.isArray(tokens) ? tokens : [tokens];
  const validTokens = list.filter(Boolean);
  if (validTokens.length === 0) return;

  const message = {
    notification: { title, body },
    data: Object.fromEntries(
      Object.entries(data).map(([k, v]) => [k, String(v)]),
    ),
    tokens: validTokens,
  };

  try {
    const response = await admin.messaging().sendEachForMulticast(message);
    console.log(
      `📲 FCM: ${response.successCount} envoyées, ${response.failureCount} échouées`,
    );
    // Nettoyer les tokens invalides
    response.responses.forEach((resp, idx) => {
      if (!resp.success && resp.error?.code === 'messaging/registration-token-not-registered') {
        // TODO: supprimer le token de la DB
        console.log(`Token expiré: ${validTokens[idx]}`);
      }
    });
  } catch (err) {
    console.error('Erreur FCM:', err);
  }
}

module.exports = { sendToTokens, init };
```

### Créer le modèle DeviceToken

`backend/prisma/schema.prisma` — ajouter :

```prisma
model DeviceToken {
  id        String   @id @default(uuid())
  userId    String
  token     String   @unique
  platform  String   // "android" | "ios" | "web"
  createdAt DateTime @default(now())
  updatedAt DateTime @updatedAt

  user User @relation(fields: [userId], references: [id], onDelete: Cascade)

  @@index([userId])
}
```

Et ajouter la relation dans `model User` :

```prisma
model User {
  // ... existant
  deviceTokens DeviceToken[]
}
```

Puis :

```bash
npx prisma migrate dev --name add-device-tokens
```

### Créer la route d'enregistrement

`backend/src/routes/notifications.js` :

```js
'use strict';

const { Router } = require('express');
const { z } = require('zod');
const prisma = require('../config/db');
const { authMiddleware } = require('../middlewares/auth');
const { validateBody } = require('../middlewares/validate');
const fcm = require('../services/fcm');

const router = Router();

const registerSchema = z.object({
  token: z.string().min(10),
  platform: z.enum(['android', 'ios', 'web']).default('android'),
});

router.post(
  '/register',
  authMiddleware,
  validateBody(registerSchema),
  async (req, res) => {
    const { token, platform } = req.body;
    const device = await prisma.deviceToken.upsert({
      where: { token },
      update: { userId: req.user.id, platform, updatedAt: new Date() },
      create: { userId: req.user.id, token, platform },
    });
    res.json({ data: device });
  },
);

router.delete('/unregister', authMiddleware, async (req, res) => {
  const { token } = req.body;
  await prisma.deviceToken
    .deleteMany({ where: { token, userId: req.user.id } })
    .catch(() => {});
  res.json({ data: { ok: true } });
});

module.exports = router;
```

Dans `backend/src/index.js` :

```js
app.use('/api/notifications', require('./routes/notifications'));
```

### Déclencher les notifications

#### Nouvelle réponse (questionController)

```js
// Dans addAnswer, après la création :
if (question.authorId !== req.user.id) {
  const tokens = await prisma.deviceToken.findMany({
    where: { userId: question.authorId },
    select: { token: true },
  });
  await fcm.sendToTokens(
    tokens.map(t => t.token),
    'Nouvelle réponse',
    `${req.user.firstName} a répondu à votre question.`,
    { type: 'answer', questionId: question.id },
  );
}
```

#### Nouveau message (messageController)

```js
// Dans send, après création :
const recipientId = conv.userAId === req.user.id ? conv.userBId : conv.userAId;
const tokens = await prisma.deviceToken.findMany({
  where: { userId: recipientId },
  select: { token: true },
});
await fcm.sendToTokens(
  tokens.map(t => t.token),
  req.user.firstName,
  content.substring(0, 100),
  { type: 'message', conversationId: id },
);
```

#### RDV confirmé/refusé (appointmentController)

```js
// Dans updateStatus :
const targetId = item.studentId;
const tokens = await prisma.deviceToken.findMany({
  where: { userId: targetId },
  select: { token: true },
});
await fcm.sendToTokens(
  tokens.map(t => t.token),
  'Rendez-vous mis à jour',
  `Votre RDV est maintenant "${status}".`,
  { type: 'appointment', appointmentId: item.id },
);
```

---

## 📱 Étape 6 — Côté Flutter : enregistrer le token

Dans `lib/core/services/notification_service.dart` :

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import '../network/api_client.dart';

class NotificationService {
  NotificationService(this._api);
  final ApiClient _api;

  Future<void> init() async {
    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission();

    final token = await fcm.getToken();
    if (token != null) {
      await _api.post('/notifications/register', body: {
        'token': token,
        'platform': defaultTargetPlatform.name,
      });
    }

    // Token refresh
    fcm.onTokenRefresh.listen((newToken) {
      _api.post('/notifications/register', body: {
        'token': newToken,
        'platform': defaultTargetPlatform.name,
      });
    });

    // Foreground messages
    FirebaseMessaging.onMessage.listen((message) {
      print('📲 Foreground: ${message.notification?.title}');
      // Afficher via flutter_local_notifications si tu veux
    });
  }
}
```

Intégrer dans `main.dart` après le login :

```dart
final notificationService = NotificationService(api);
await notificationService.init();
```

---

## 🧪 Étape 7 — Test rapide

### Test 1 : envoyer une notification depuis la console Firebase

1. Console Firebase → **Engagement** → **Messaging**
2. **Créer votre première campagne** → **Notifications Firebase**
3. Titre : "Test EduConnect"
4. Corps : "Salut depuis FCM !"
5. **Envoyer un message test** → colle le token de l'app (visible dans les logs)

### Test 2 : déclencher depuis l'app

Pose une question, puis connecte-toi avec un autre compte et réponds → l'auteur devrait recevoir une notif.

---

## 🔒 Sécurité

- **Ne jamais** commit `firebase-service-account.json` ou `google-services.json` avec des clés privées
- Configurer des **règles de sécurité** Firestore si tu utilises Firestore (non requis pour FCM pur)
- Rate-limit l'endpoint `/notifications/register` pour éviter le spam

---

## 🐛 Problèmes fréquents

| Erreur | Solution |
|--------|----------|
| `PERMISSION_DENIED` | Vérifier que `google-services.json` est bien placé |
| `messaging/registration-token-not-registered` | L'app a été désinstallée — nettoyer le token |
| Notif reçue mais pas affichée | Ajouter `flutter_local_notifications` en parallèle (cf. `main.dart`) |
| iOS ne reçoit rien | Configurer APNs dans Xcode (Capabilities → Push Notifications) |

---

## 📚 Ressources

- [Documentation officielle FCM](https://firebase.google.com/docs/cloud-messaging)
- [FlutterFire](https://firebase.flutter.dev/docs/messaging/overview)
- [Firebase Admin SDK Node.js](https://firebase.google.com/docs/admin/setup)

---

✅ Une fois configuré, les notifications push sont actives pour tous les événements clés de l'app.
