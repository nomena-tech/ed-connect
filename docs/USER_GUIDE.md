# 📖 Guide utilisateur — EduConnect

> Application mobile de mise en relation entre étudiants et enseignants.
> Ce guide explique comment utiliser EduConnect pour chaque rôle.

---

## 🎯 Vue d'ensemble

EduConnect est une application qui permet aux **étudiants** de poser des questions, partager des documents, échanger avec des enseignants et prendre des **rendez-vous** ; et aux **enseignants** de répondre aux questions, publier des annonces, gérer leurs créneaux et partager des ressources.

### Rôles disponibles

| Rôle | Description | Compte de démo |
|------|-------------|----------------|
| **Étudiant** | Pose des questions, réserve des RDV, échange avec les enseignants | `charlie.student@edu.io` / `password123` |
| **Enseignant** | Répond, publie des annonces, gère ses créneaux | `alice.teacher@edu.io` / `password123` |
| **Admin** *(réservé)* | Administration globale (non exposé dans l'UI actuelle) | — |

---

## 🚀 Premier lancement

1. **Télécharge et installe** l'application (APK Android / IPA iOS, ou via `flutter run` en dev).
2. **Écran d'accueil** : tu arrives sur le **splash screen** avec le logo EduConnect.
3. **Pas de compte ?** Clique sur **"Créer un compte"**.
4. **Tu as un compte ?** Saisis ton email et ton mot de passe, puis **"Se connecter"**.

> 💡 Pour la démo, utilise les comptes pré-configurés (voir tableau ci-dessus).

---

## 👤 Inscription

1. Ouvre l'écran **S'inscrire**.
2. Remplis les champs :
   - **Prénom** et **Nom**
   - **Email** (unique, format valide)
   - **Mot de passe** (6 caractères minimum)
   - **Rôle** : Étudiant ou Enseignant
   - **Département** (optionnel — ex. *L2 Informatique*, *Mathématiques*)
3. Clique sur **"Créer mon compte"**.
4. Tu es automatiquement connecté et redirigé vers l'écran principal.

> ⚠️ Si l'email est déjà utilisé, un message d'erreur s'affiche. Choisis-en un autre.

---

## 🔐 Connexion

1. Ouvre l'écran **Se connecter**.
2. Saisis ton **email** et ton **mot de passe**.
3. Clique sur **"Se connecter"**.
4. L'app garde ta session active jusqu'à déconnexion explicite (token chiffré sur l'appareil).

> 🔒 Les identifiants ne sont jamais envoyés en clair : mot de passe hashé en **bcrypt** côté serveur.

---

## 🏠 Écran d'accueil

Après connexion, l'écran d'accueil affiche un **menu principal** avec accès rapide à :

- ❓ **Questions** — voir, poser, répondre
- 💬 **Messages** — conversations 1-à-1
- 📄 **Documents** — cours, exercices, annales
- 📢 **Annonces** — publications par les enseignants
- 📅 **Rendez-vous** — créneaux et réservations
- 👤 **Profil** — tes infos et paramètres

---

## ❓ Module Questions

### Parcourir les questions
1. Ouvre l'onglet **Questions**.
2. La liste affiche les 20 questions les plus récentes.
3. **Filtres disponibles** (en haut de l'écran) :
   - Par **matière** (Informatique, Maths, etc.)
   - Par **statut** (Ouverte, Répondue, Fermée)
   - **Recherche textuelle** par mot-clé dans le titre

### Poser une question
1. Clique sur le bouton **+** en bas à droite.
2. Remplis :
   - **Titre** (5 caractères min., 200 max.)
   - **Contenu** (10 caractères min.)
   - **Matière**
   - **Enseignant ciblé** *(optionnel — sinon, tous les enseignants de la matière peuvent répondre)*
3. **Publier**. Ta question apparaît en haut de la liste.

### Répondre (étudiants + enseignants)
1. Ouvre une question.
2. Lis les réponses existantes.
3. Saisis ta réponse dans le champ texte.
4. **Envoyer**. La question passe automatiquement au statut **"Répondue"**.

### Accepter une réponse (auteur uniquement)
1. Ouvre ta question.
2. Sur la réponse qui te convient, clique sur l'icône **✓ Accepter**.
3. Les autres réponses sont automatiquement marquées comme non-acceptées.
4. Une seule réponse peut être acceptée à la fois.

---

## 💬 Module Messages

### Démarrer une conversation
1. Ouvre l'onglet **Messages**.
2. Clique sur le bouton **+ Nouvelle conversation**.
3. Sélectionne un utilisateur dans la liste.
4. La conversation est créée (ou retrouvée si elle existe déjà).
5. Envoie ton premier message.

### Envoyer un message
1. Ouvre une conversation existante.
2. Saisis ton message dans le champ en bas.
3. Clique sur l'icône **➤ Envoyer**.
4. Le destinataire reçoit une notification (locale, et push si FCM activé).

### Marquer comme lu
Les messages s'auto-marquent comme lus quand tu ouvres la conversation.

### Indicateurs
- 🔵 **Pastille bleue** : nombre de messages non lus
- 🕒 **Horodatage** : date/heure de chaque message

---

## 📄 Module Documents

### Parcourir les documents
1. Ouvre l'onglet **Documents**.
2. Filtres disponibles :
   - Par **catégorie** : Cours, Exercice, Examen, Référence, Autre
   - Par **matière**
   - **Recherche** par titre

### Télécharger un document
1. Clique sur un document.
2. Le **viewer PDF intégré** s'ouvre.
3. Tu peux zoomer, défiler, et naviguer entre les pages.

> 💡 Les documents sont servis directement par le backend (dossier `backend/uploads/`).

### Téléverser (enseignants)
1. Clique sur **+ Téléverser**.
2. Sélectionne un fichier (PDF, image, Office, texte — max 20 Mo).
3. Remplis :
   - **Titre**
   - **Description** *(optionnel)*
   - **Catégorie**
   - **Matière**
4. **Publier**.

---

## 📢 Module Annonces

### Lire les annonces
1. Ouvre l'onglet **Annonces**.
2. Les annonces s'affichent par ordre de **priorité** puis de **date**.
3. Filtres :
   - Par **matière**
   - Par **priorité** (Faible, Normale, Haute, Urgente)
   - **Recherche** par mot-clé

> 🔴 Les annonces **urgentes** apparaissent en haut avec un badge rouge.

### Publier (enseignants uniquement)
1. Clique sur **+ Nouvelle annonce**.
2. Remplis :
   - **Titre**
   - **Contenu**
   - **Matière**
   - **Priorité**
   - **Date d'expiration** *(optionnel)*
3. **Publier**. Visible par tous immédiatement.

---

## 📅 Module Rendez-vous

### Voir les RDV
1. Ouvre l'onglet **Rendez-vous**.
2. La liste affiche tes RDV à venir (en tant qu'étudiant ou enseignant).
3. Chaque RDV affiche :
   - L'autre participant
   - La matière et le sujet
   - L'horodatage
   - Le lieu
   - Le **statut** (En attente, Confirmé, Refusé, Annulé, Terminé)

### Réserver un créneau (étudiants)
1. Clique sur **+ Nouveau RDV**.
2. Choisis :
   - L'**enseignant**
   - La **matière**
   - Le **sujet** *(optionnel)*
   - La **date/heure de début** et **fin**
   - Le **lieu** *(optionnel)*
   - **Notes** *(optionnel)*
3. **Réserver**. Le statut initial est **"En attente"**.

> ⚠️ Le système refuse les créneaux qui se chevauchent.

### Confirmer / refuser (enseignants)
1. Ouvre un RDV en attente.
2. Clique sur **✓ Confirmer** ou **✗ Refuser**.
3. Le statut est mis à jour et l'étudiant est notifié.

---

## 👤 Profil & paramètres

1. Ouvre l'onglet **Profil** (icône en bas à droite).
2. Tu peux :
   - Voir et **modifier** tes informations (prénom, nom, département, bio)
   - **Changer ton mot de passe** (saisie de l'ancien + nouveau)
   - Te **déconnecter** (efface le token local)

---

## 🔔 Notifications

L'app utilise deux types de notifications :

### 1. **Notifications locales** (toujours actives)
S'affichent même si l'app est fermée, pour :
- Nouvelles réponses à tes questions
- Nouveaux messages
- Changements de statut de RDV

### 2. **Notifications push** (Firebase Cloud Messaging, si configuré)
- Reçois les alertes même sur un autre device
- Configuration : voir [`docs/FCM_SETUP.md`](./FCM_SETUP.md)

---

## ❓ FAQ

**Q : J'ai oublié mon mot de passe.**
R : Pas encore de procédure de reset automatique. Contacte un admin pour régénérer ton mot de passe.

**Q : Pourquoi ma question n'apparaît pas dans les premiers résultats ?**
R : Les questions sont triées par date. Si tu veux voir les plus populaires, regarde le compteur de vues.

**Q : Puis-je modifier ma question après publication ?**
R : Oui, ouvre ta question, clique sur l'icône ✏️. Mais attention : les enseignants ont peut-être déjà répondu.

**Q : Comment supprimer un document que j'ai partagé ?**
R : Ouvre le document, clique sur l'icône 🗑️. Seul l'auteur (ou un admin) peut supprimer.

**Q : L'app est-elle disponible hors-ligne ?**
R : Non pour l'instant. Une connexion Internet est requise pour toutes les fonctionnalités.

**Q : Mes données sont-elles sécurisées ?**
R : Oui. Authentification JWT, mots de passe hashés (bcrypt), tokens chiffrés en local (Keychain iOS / EncryptedSharedPreferences Android).

---

## 🆘 Support

- **Email** : support@educonnect.io
- **GitHub Issues** : https://github.com/educonnect/edu_connect/issues
- **Documentation technique** : [`README.md`](../README.md), [`docs/architecture.md`](./architecture.md)

---

✨ _Bonne utilisation d'EduConnect !_
