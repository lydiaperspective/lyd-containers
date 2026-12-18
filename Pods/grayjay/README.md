# Grayjay Desktop (Selkies)

Grayjay runs as a single application in a headless Wayland session and is streamed to a browser by [Selkies](https://docs.selkies.io/latest/). Selkies handles the display, browser input, audio and live display resizing; noVNC, TigerVNC, websockify and a full desktop environment are not used.

## Setup

1. Copy `.env.example` to `.env`.
2. Set `SELKIES_BASIC_AUTH_PASSWORD` in `.env` to a unique, strong password.
3. Start the container from this directory:

   ```sh
   podman compose up -d --build
   ```

4. Open `http://127.0.0.1:4000` locally, or keep using the existing Tailscale Serve service that proxies to `http://127.0.0.1:4000`.
5. Sign in with the Selkies username and password configured in `.env`.

The container listens on port 8080 internally and is bound to host loopback port 4000 by default (`KIOSK_HTTP_PORT=4000` in `.env.example`). HTTPS is terminated by Tailscale Serve; Selkies basic authentication remains enabled as an additional access layer.

## Persistence

The entire Grayjay user home is mounted at `/var/lydsrv/Config/grayjay/config`. This preserves Grayjay sign-ins, cookies, plugins, subscriptions, settings and downloads across rebuilds.

## Display backend

The image requests Selkies' headless Wayland backend. Selkies can fall back to its X11 backend if the host cannot provide a usable Wayland renderer; either backend retains Selkies' browser-driven dynamic display sizing. The session is locked to Grayjay rather than presenting a general desktop.

The base image is pinned to Selkies 2.3.0 on Debian Trixie. Update `SELKIES_VERSION` in `.env` when intentionally upgrading Selkies.
