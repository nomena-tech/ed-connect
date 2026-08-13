# 📸 Comment prendre les captures d'écran

> Ce guide explique comment générer les captures des écrans principaux d'EduConnect pour la documentation.

---

## 🎯 Écrans à capturer

| # | Écran | Fichier cible | Compte à utiliser |
|---|-------|---------------|-------------------|
| 1 | Splash / Login | `01-login.png` | — |
| 2 | Register | `02-register.png` | — |
| 3 | Home (menu principal) | `03-home.png` | `charlie.student@edu.io` |
| 4 | Liste des questions | `04-questions.png` | `charlie.student@edu.io` |
| 5 | Détail d'une question | `05-question-detail.png` | `charlie.student@edu.io` |
| 6 | Liste des messages | `06-messages.png` | `charlie.student@edu.io` |
| 7 | Conversation / Chat | `07-chat.png` | `charlie.student@edu.io` |
| 8 | Liste des documents | `08-documents.png` | `charlie.student@edu.io` |
| 9 | Viewer PDF | `09-pdf-viewer.png` | `charlie.student@edu.io` |
| 10 | Liste des annonces | `10-announcements.png` | `charlie.student@edu.io` |
| 11 | Liste des RDV | `11-appointments.png` | `alice.teacher@edu.io` |
| 12 | Profil | `12-profile.png` | `charlie.student@edu.io` |

---

## 🛠️ Méthode 1 — Manuelle (émulateur + Android Studio)

### Prérequis
- Android Studio installé
- Émulateur Android lancé (ou device USB en debug)
- Backend démarré + base seedée (`npm run db:seed`)

### Étapes

```bash
# 1. Lancer l'app
cd edu_connect_app
flutter run

# 2. Naviguer dans l'app et capturer chaque écran
#    Raccourci : Ctrl+S dans l'émulateur Android (Power + Volume-)
#    Les captures sont dans : ~/Pictures/Screenshots/ sur l'émulateur
```

```bash
# 3. Récupérer les captures
adb pull /sdcard/Pictures/Screenshots/ docs/screenshots/
```

```bash
# 4. Renommer selon le tableau ci-dessus
cd docs/screenshots/
mv Screenshot_20240810_120000.png 01-login.png
mv Screenshot_20240810_120100.png 02-register.png
# ... etc
```

---

## 🛠️ Méthode 2 — Automatisée (recommandée)

### Script Dart intégré

Crée un fichier `integration_test/screenshots_test.dart` :

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:edu_connect/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Captures automatiques des écrans', (tester) async {
    app.main();
    await tester.pumpAndSettle(const Duration(seconds: 3));

    Future<void> shot(String name) async {
      await binding.convertFlutterSurfaceToImage();
      await tester.pumpAndSettle();
      await binding.takeScreenshot(name);
    }

    // Connexion
    await tester.enterText(find.byKey(const Key('email')), 'charlie.student@edu.io');
    await tester.enterText(find.byKey(const Key('password')), 'password123');
    await tester.tap(find.byKey(const Key('login-btn')));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    await shot('03-home');

    // ... naviguer entre les onglets et capturer
  });
}
```

### Lancer la capture

```bash
# Ajouter la dépendance dans pubspec.yaml
# dev_dependencies:
#   integration_test:
#     sdk: flutter

cd edu_connect_app
flutter test integration_test/screenshots_test.dart \
  -d emulator-5554 \
  --reporter expanded
```

Les PNG sont générés dans `build/integration_test_screenshots/`. Copie-les dans `docs/screenshots/`.

---

## 🛠️ Méthode 3 — Rapide (sans émulateur)

Si tu n'as pas le temps de lancer l'app, utilise des **maquettes statiques** :

### Outils
- [Figma](https://figma.com) (gratuit)
- [Mockup.io](https://mockup.io)
- Générateur de mockups [mockuphone.com](https://mockuphone.com)

### Gabarit
Un template Figma "Mobile Mockup" avec un cadre iPhone/Android, et tu colles tes designs Material 3 (couleurs indigo `#3B4FCC` + cyan `#06B6D4`).

---

## ✅ Validation

Une fois les captures ajoutées, mets à jour le `README.md` pour les afficher :

```markdown
## Aperçu de l'application

| Login | Home | Questions | Messages |
|-------|------|-----------|----------|
| ![](docs/screenshots/01-login.png) | ![](docs/screenshots/03-home.png) | ![](docs/screenshots/04-questions.png) | ![](docs/screenshots/06-messages.png) |
```

---

## 📤 Commit

```bash
git add docs/screenshots/
git commit -m "docs: ajout des captures d'écran de l'application"
git push
```

---

> 💡 **Astuce** : pour une démo encore plus parlante, enregistre une **vidéo de 2-3 minutes** en utilisant [`scrcpy`](https://github.com/Genymobile/scrcpy) (mirroring Android avec enregistrement intégré).
