FROM node:24-alpine AS dependencies
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

FROM dependencies AS frontend-build
COPY index.html vite.config.js ./
COPY src ./src
COPY data ./data
COPY assets ./assets
RUN npm run build

FROM node:24-alpine AS server
ENV NODE_ENV=production
ENV PORT=8787
WORKDIR /app
COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --chown=node:node package.json ./
COPY --chown=node:node server ./server
COPY --chown=node:node src ./src
COPY --chown=node:node data ./data
USER node
EXPOSE 8787
CMD ["node", "server/authoritative.js"]

FROM nginx:stable-alpine AS frontend
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=frontend-build /app/dist /usr/share/nginx/html
EXPOSE 80
