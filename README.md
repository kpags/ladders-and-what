# Ladders... And What?!

Vue/Vite frontend with an authoritative Node.js WebSocket game server.

Copy `.env.example` to `.env` if you do not already have one. The existing
`FRONTEND_PORT=8081` setting works for both Docker and local development.

## Docker Compose

With Docker running, build and start both services:

```sh
docker compose up --build -d
```

Open `http://localhost:8081` (or the `FRONTEND_PORT` in `.env`). Other devices
can use `http://<your-host-IP>:8081`.

Compose builds the frontend and serves it with Nginx. The browser connects to
`/ws` on that same address; Nginx forwards WebSocket traffic to the private
`server:8787` service. Only the frontend port is published. No WebSocket URL or
host IP needs to be supplied at build time. HTTPS deployments automatically
use `wss://` when TLS is terminated by an upstream proxy that supports WebSocket
upgrades.

Changing `FRONTEND_PORT` only requires `docker compose up -d`; rebuild after
source changes. Local `.env*` files are excluded from Docker builds, so local
`VITE_WS_URL` overrides do not affect the container frontend.

```sh
docker compose logs -f
docker compose down
```

Game rooms live in server memory and are lost when the server restarts.

## Local development

Use Node.js 22.9+ (Node.js 24 recommended) and install dependencies:

```sh
npm ci
```

Run these commands in separate terminals:

```sh
npm run server
npm run dev
```

The frontend reads `FRONTEND_PORT` from `.env` and proxies `/ws` to the local
server's `PORT` (default `8787`). The server also reads `.env`; shell environment
variables take precedence. Vite additionally supports its normal `.env.local`
and mode-specific files; keep shared port settings in `.env`. If the frontend
port is occupied, Vite fails instead of silently choosing a different port.
Stop any Docker deployment using the same frontend port before running locally.

To check a production build locally, keep `npm run server` running and use:

```sh
npm run build
npm run preview
```

Preview uses the same `FRONTEND_PORT` and WebSocket proxy. Without a configured
frontend port, development defaults to `5173`, preview to `4173`, and Docker to
`5173`. `VITE_WS_URL` remains available as an optional local/build-time override
when intentionally using a separately hosted WebSocket server.

Run the existing gameplay and asset checks with `npm test`.
