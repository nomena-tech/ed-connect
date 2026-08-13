# ── Étape 1 : build des dépendances ──────────────────────────────────
FROM node:18-alpine AS deps
WORKDIR /app
COPY package*.json ./
COPY prisma ./prisma/
RUN npm ci --only=production
RUN npx prisma generate

# ── Étape 2 : image finale ──────────────────────────────────────────
FROM node:18-alpine
WORKDIR /app

# Outils utiles pour le debug
RUN apk add --no-cache curl

# Copier les dépendances depuis l'étape 1
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/node_modules/.prisma ./node_modules/.prisma

# Code source
COPY . .

# Créer le dossier d'uploads
RUN mkdir -p /app/uploads

# Variables d'environnement par défaut
ENV NODE_ENV=production
ENV PORT=4000

EXPOSE 4000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD curl -f http://localhost:4000/api/health || exit 1

# Démarrage : migration + lancement
CMD ["sh", "-c", "npx prisma migrate deploy && node src/index.js"]
