# 🤝 Guide de contribution

Merci de votre intérêt pour **EduConnect** ! 🎉

## 🛠️ Setup local

```bash
# 1. Fork & clone
git clone https://github.com/VOTRE-USER/edu_connect.git
cd edu_connect

# 2. Backend
cd backend
cp .env.example .env
npm install
npm run db:generate
npm run db:migrate
npm run db:seed
npm run dev

# 3. Frontend (autre terminal)
cd ../edu_connect_app
flutter pub get
flutter run
```

## 📐 Conventions de code

### Backend (Node.js)
- **Style** : Airbnb (`.eslintrc.cjs` déjà configuré)
- **Imports** : triés par catégorie (node, externals, locaux)
- **Nommage** : `camelCase` variables, `PascalCase` classes
- **Async/await** : pas de callbacks ni `.then()` dans le nouveau code
- **Validation** : Zod pour toute entrée utilisateur
- **Erreurs** : utiliser `next(err)` et laisser le handler central gérer

### Frontend (Dart/Flutter)
- **Style** : `flutter_lints` (par défaut Dart 3)
- **Architecture** : Clean Architecture — `domain/` (pur) → `data/` (impl) → `presentation/` (UI)
- **State** : `Provider` + `ChangeNotifier`
- **Nommage** : fichiers en `snake_case`, classes en `PascalCase`
- **Widgets** : découper en sous-widgets dès que > 100 lignes

## 🔀 Workflow Git

```bash
# Branche feature
git checkout -b feat/ma-fonctionnalite
git commit -m "feat: ajout de la fonctionnalité X"
git push origin feat/ma-fonctionnalite
# Ouvrir une Pull Request
```

### Conventional Commits

- `feat:` nouvelle fonctionnalité
- `fix:` correction de bug
- `docs:` documentation uniquement
- `style:` formatting, pas de logique
- `refactor:` réorganisation de code
- `test:` ajout de tests
- `chore:` maintenance (deps, build)

## ✅ Checklist avant PR

- [ ] Les tests passent (`npm test` et `flutter test`)
- [ ] Le linter passe (`npm run lint` et `flutter analyze`)
- [ ] La documentation est mise à jour si besoin
- [ ] Les migrations Prisma sont versionnées
- [ ] Aucun fichier sensible commité (`.env`, clés, etc.)

## 🐛 Rapporter un bug

Ouvrir une **Issue** avec :
- Description claire
- Étapes de reproduction
- Comportement attendu vs observé
- Captures d'écran (si pertinent)
- Version de l'app, OS, device

## 💡 Proposer une fonctionnalité

Ouvrir une **Issue** avec le tag `enhancement` :
- Problème résolu
- Solution proposée
- Alternatives envisagées

---

🙏 Merci de contribuer !
