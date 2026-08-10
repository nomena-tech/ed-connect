# Frontend — EduConnect (Flutter)

Application mobile Flutter (Material 3) qui consomme l'API EduConnect.

## Lancement

```bash
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:4000/api
```

> **Émulateur Android** : `http://10.0.2.2:4000/api` (10.0.2.2 = localhost de la machine hôte).
> **iOS simulator** : `http://localhost:4000/api`.
> **Appareil physique** : `http://<IP-de-votre-machine>:4000/api`.

## Architecture

Clean Architecture sur 3 couches :

```
lib/
├── core/          # transversal (theme, errors, network, storage)
├── domain/        # entités + interfaces de repositories (pur Dart)
├── data/          # implémentations des repositories (appels API)
└── presentation/  # providers (Provider) + screens + widgets
```

### Pourquoi pas Riverpod / BLoC ?

Le projet utilise **Provider** pour rester léger et lisible — il y a 6 providers seulement,
chacun correspondant à une feature. Riverpod / BLoC seraient pertinents pour une
équipe plus grande ou un état plus dérivé.

## Identité visuelle

| Élément         | Valeur                                       |
|-----------------|----------------------------------------------|
| Direction       | "Bridge" — pont étudiants ↔ enseignants      |
| Palette primaire| Indigo `#3B4FCC` → Cyan `#06B6D4` (gradient) |
| Accent          | Corail `#F97066`                            |
| Typographie     | Inter (Regular → ExtraBold)                  |
| Grille          | 4pt — espacements 4/8/12/16/24/32/48        |
| Composants      | Material 3 sur-mesure (cards, chips, inputs) |

Voir `lib/core/theme/` pour les détails.

## Écrans

| Écran                     | Route                            |
|---------------------------|----------------------------------|
| Splash                    | `AppRouter`                      |
| Login                     | `screens/auth/login_screen.dart` |
| Register                  | `screens/auth/register_screen.dart` |
| Home (NavigationBar)      | `screens/home/home_screen.dart`  |
| Questions                 | `screens/questions/questions_screen.dart` |
| Détail question           | `screens/questions/question_detail_screen.dart` |
| Conversations             | `screens/messages/messages_screen.dart` |
| Chat                      | `screens/messages/chat_screen.dart` |
| Documents                 | `screens/documents/documents_screen.dart` |
| Viewer PDF                | `screens/documents/pdf_viewer_screen.dart` |
| Annonces                  | `screens/announcements/announcements_screen.dart` |
| Rendez-vous               | `screens/appointments/appointments_screen.dart` |
| Profil                    | `screens/profile/profile_screen.dart` |