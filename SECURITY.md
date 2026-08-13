# 🔒 Sécurité

## Versions supportées

| Version | Supportée |
|---------|-----------|
| 1.x     | ✅         |

## Rapporter une vulnérabilité

**Merci de ne PAS ouvrir d'issue publique** pour les failles de sécurité.

Envoyez un email à **security@educonnect.io** avec :
- Description de la vulnérabilité
- Étapes de reproduction
- Impact potentiel
- Preuve de concept (si applicable)

Nous répondons sous **48 heures**.

## Mesures de sécurité en place

- Authentification JWT (access + refresh)
- Mots de passe hashés (bcrypt, 12 rounds)
- Tokens chiffrés en local (Keychain iOS / EncryptedSharedPreferences Android)
- Helmet.js (headers HTTP)
- CORS restrictif
- Rate limiting (500 req / 15 min)
- Validation Zod sur toutes les entrées
- Uploads limités à 20 Mo avec filtrage de type

## Configuration recommandée en production

```bash
# Générer des secrets forts
openssl rand -hex 64  # JWT_SECRET
openssl rand -hex 64  # JWT_REFRESH_SECRET

# Configurer HTTPS (obligatoire)
# Utiliser un reverse proxy (Nginx, Caddy)
# Activer les logs d'audit
# Surveiller les dépendances (npm audit, dart pub deps)
```
