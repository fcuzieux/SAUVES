# --- Étape 1 : build de l'app (Vite) ---
FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# Clef CARTO éventuelle, injectée au build (voir .env / docker-compose.yml)
ARG VITE_CARTO_API_KEY=
ENV VITE_CARTO_API_KEY=$VITE_CARTO_API_KEY
RUN npm run build

# --- Étape 2 : servi statique par nginx ---
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
