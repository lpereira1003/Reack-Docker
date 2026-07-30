# Etapa 1: compila la aplicacion React con Node y pnpm.
FROM node:22-alpine AS build

WORKDIR /app

# Habilita Corepack para usar pnpm dentro de la imagen.
RUN corepack enable

# Copia solo los archivos de dependencias primero para aprovechar la cache.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile

# Copia el resto del codigo y genera la version de produccion.
COPY . .
RUN pnpm build

# ETAPA 2: PRODUCCION
# Etapa 2: sirve los archivos estaticos compilados con nginx.
FROM nginx:1.27-alpine AS production

# Publica el contenido generado por Vite en el directorio web de nginx.
COPY --from=build /app/dist /usr/share/nginx/html

#Puerto a exponer
EXPOSE 80

# Mantiene nginx ejecutandose en primer plano dentro del contenedor.
CMD ["nginx", "-g", "daemon off;"]
