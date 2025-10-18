# =============== Etapa DEV: Vite con HMR ===============
FROM node:20-bullseye AS dev
WORKDIR /workspace

# 1) Instala deps usando solo los archivos de manifiesto para cachear bien
COPY package*.json ./
# Si hay lockfile usamos npm ci para builds reproducibles
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

# (Paso 3.1) Instala Vitest y utilidades de testing en la imagen de DEV
# Nota: esto actualiza node_modules de la imagen; idealmente también añade estas deps al package.json del frontend.
RUN npm i -D vitest jsdom @testing-library/react @testing-library/user-event @testing-library/jest-dom

# 2) Copia el resto del código (src, configs, etc.)
COPY . .

# Vite escuchando fuera del contenedor (HMR desde host)
ENV HOST=0.0.0.0
EXPOSE 5173

# Comando por defecto de desarrollo
CMD ["npm", "run", "dev", "--", "--host", "0.0.0.0"]

# =============== Etapa BUILD (para prod) ===============
FROM node:20-bullseye AS build
WORKDIR /workspace

# Instala deps
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi

# Copia el código
COPY . .

# Build de la app (usa devDependencies como Tailwind/Vite)
RUN npm run build

# =============== Etapa PROD: Nginx ===============
FROM nginx:1.27-alpine AS prod
# Tu nginx.conf ya debe tener el fallback SPA (try_files ...)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copiamos los estáticos ya compilados
COPY --from=build /workspace/dist /usr/share/nginx/html
EXPOSE 80

# Imagen final sirve estáticos con Nginx
