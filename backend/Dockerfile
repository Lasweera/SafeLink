FROM node:22-slim AS build
WORKDIR /srv
RUN apt-get update && apt-get install -y --no-install-recommends openssl
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx prisma generate && npm run build

FROM node:22-slim
WORKDIR /srv
ENV NODE_ENV=production
RUN apt-get update && apt-get install -y --no-install-recommends openssl && rm -rf /var/lib/apt/lists/*
COPY --from=build /srv/node_modules ./node_modules
COPY --from=build /srv/dist ./dist
COPY --from=build /srv/prisma ./prisma
COPY package.json ./
COPY content ./content
COPY data ./data
COPY scripts ./scripts
# Shared screenshots. Mount a volume here, or implement BlobStore for object storage.
ENV UPLOAD_DIR=/srv/uploads
RUN mkdir /srv/uploads && chown node /srv/uploads
USER node
EXPOSE 3000
# Run `npx prisma migrate deploy` as a release step before starting a new version.
CMD ["node", "dist/main.js"]
