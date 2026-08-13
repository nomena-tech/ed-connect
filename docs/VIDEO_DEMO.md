# 🎬 Scénario de démonstration vidéo

> **Objectif** : présenter EduConnect en **2 à 3 minutes**, de manière claire et rythmée.

---

## 🎯 Plan de la vidéo

| Timing | Étape | Ce qu'on voit | Ce qu'on dit |
|--------|-------|---------------|--------------|
| 0:00 | **Intro** | Logo + nom + tagline | "EduConnect, le pont entre étudiants et enseignants." |
| 0:15 | **Splash + Login** | Animation splash, écran login | "Connexion simple et sécurisée par JWT." |
| 0:30 | **Inscription** | Formulaire register | "Création de compte en quelques secondes." |
| 0:50 | **Home** | Écran principal avec menu | "6 modules : questions, messages, documents, annonces, RDV, profil." |
| 1:05 | **Poser une question** | Création de question | "Un étudiant pose une question à un enseignant." |
| 1:20 | **Répondre** | Détail + réponse (compte teacher) | "L'enseignant répond, la question passe en 'répondue'." |
| 1:35 | **Accepter** | Action sur la réponse | "L'étudiant accepte la meilleure réponse." |
| 1:50 | **Messages** | Liste conversations + chat | "Messagerie 1-à-1, suivi des non-lus." |
| 2:05 | **Documents** | Liste + viewer PDF | "Partage de documents avec viewer intégré." |
| 2:20 | **Annonces** | Liste filtrée par priorité | "Les enseignants publient des annonces par priorité." |
| 2:35 | **RDV** | Création + confirmation | "Réservation de créneaux, gestion des conflits." |
| 2:50 | **Profil + logout** | Édition profil, déconnexion | "Gestion du profil, déconnexion propre." |
| 3:00 | **Outro** | Logo + repo GitHub | "Code open-source, backend Node + Prisma, app Flutter." |

---

## 🎙️ Script voix-off (à enregistrer)

> **Voix** : posée, claire, rythme modéré.

> **"EduConnect, c'est l'outil qui rapproche les étudiants et les enseignants.**
>
> **Connexion sécurisée par JWT, inscription en quelques secondes.**
>
> **Six modules pour couvrir tous les besoins : questions, messages, documents, annonces, rendez-vous, et bien sûr la gestion du profil.**
>
> **Un étudiant pose une question. L'enseignant répond, et la communauté apprend.**
>
> **L'étudiant peut accepter la meilleure réponse pour la mettre en avant.**
>
> **La messagerie 1-à-1 permet un suivi personnalisé. Les compteurs de non-lus évitent de perdre un message.**
>
> **Le partage de documents avec viewer PDF intégré facilite l'accès aux ressources.**
>
> **Les enseignants publient des annonces par priorité — les urgentes remontent en tête.**
>
> **Et pour réviser en tête-à-tête, la réservation de créneaux avec gestion automatique des conflits.**
>
> **Un projet full-stack, Flutter à l'avant, Node.js et Prisma à l'arrière, PostgreSQL en base.**
>
> **Open-source, prêt à l'emploi. Merci !"**

---

## 🛠️ Outils pour enregistrer

| Outil | OS | Usage |
|-------|-----|-------|
| **scrcpy** | Win/Mac/Linux | Mirroring Android + enregistrement intégré |
| **Android Studio** | Tous | Record tool dans Logcat |
| **QuickTime Player** | macOS | Enregistrement d'écran iOS/iPhone |
| **OBS Studio** | Tous | Streaming + enregistrement multi-sources |
| **iOS Simulator + Xcode** | macOS | `xcrun simctl io booted recordVideo` |

### Commande scrcpy pour enregistrer

```bash
scrcpy --record demo.mp4 --time-limit 180
```

### Commande simulateur iOS

```bash
xcrun simctl io booted recordVideo --codec=h264 demo.mp4
# Ctrl+C pour arrêter
```

---

## ✂️ Montage

- **Logiciel** : DaVinci Resolve (gratuit), OpenShot, ou même CapCut
- **Ajoute** : musique libre de droits ([Pixabay Music](https://pixabay.com/music/)), sous-titres, transitions douces entre les écrans
- **Ratio** : 1080×1920 (vertical pour mobile, format TikTok/Instagram Reels) **ou** 1920×1080 (horizontal pour YouTube)

---

## 📤 Publication

- **YouTube** (non listé si privé) : pour le repo GitHub
- **LinkedIn** : pour le portfolio
- **README** : intègre la vidéo via

```markdown
## 🎬 Démonstration

[![Vidéo de démo](https://img.youtube.com/vi/VIDEO_ID/0.jpg)](https://www.youtube.com/watch?v=VIDEO_ID)
```

---

## ✅ Checklist avant de filmer

- [ ] Backend lancé (`npm run dev`)
- [ ] Base seedée (`npm run db:seed`)
- [ ] Émulateur propre (aucune notif système, fond d'écran neutre)
- [ ] Lumière correcte si tu filmes un device physique
- [ ] Micro correct (casque ou micro USB)
- [ ] Storyboard imprimé à côté de toi

---

✨ **Bon tournage !**
