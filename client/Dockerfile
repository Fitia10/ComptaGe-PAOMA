# syntax=docker/dockerfile:1

# ---- Étape 1 : build Vite ----
FROM node:22-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# VITE_API_BASE_URL est "figée" dans le bundle au moment du build.
# C'est l'URL de l'API telle que vue DEPUIS LE NAVIGATEUR (pas depuis le conteneur).
ARG VITE_API_BASE_URL=http://localhost:8000
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL

RUN npm run build

# ---- Étape 2 : nginx pour servir le build ----
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
