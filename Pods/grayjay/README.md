# Grayjay Desktop (Arch Linux + Selkies)

Grayjay runs as a single application in a headless Wayland session and is streamed directly to a browser by [LinuxServer Selkies](https://docs.linuxserver.io/selkies/). The base image is Arch Linux, with the Selkies compositor, window manager, streaming server and browser client already provided. NoVNC, TigerVNC, websockify or a full desktop environment are used.

## Setup

1. Copy `.env.example` to `.env`.
2. Set `PASSWORD` in `.env` to a unique, strong password. `CUSTOM_USER` defaults to `grayjay`.
3. Ensure `PUID` and `PGID` match the host account that owns `/var/lydsrv`.
4. Start the container from this directory:

   ```sh
   podman compose up -d --build
   ```

5. Open `http://127.0.0.1:4000` locally, or use the existing Tailscale Serve hostname that proxies to `http://127.0.0.1:4000`.
6. Sign in with the Selkies username and password configured in `.env`.

The container listens on port 3000 internally and is bound to host loopback port 4000 by default. Selkies also exposes an internal HTTPS listener on 3001, but this deployment uses HTTP behind Tailscale Serve, so no second host port is required.

## Updating an existing deployment

The LinuxServer image persists its window-manager autostart file under `/config`. After updating an existing installation, replace the old persisted script once so it picks up the corrected session environment:

```sh
podman exec grayjay install -D -m 0755 /defaults/autostart_wayland /config/.config/labwc/autostart
podman restart grayjay
```

The existing Grayjay profile under `/var/lydsrv/Config/grayjay/config` is not removed by this update.

## Persistence

The `/config` volume is the LinuxServer desktop user's home directory and is mounted at `/var/lydsrv/Config/grayjay/config`. Grayjay stores its application profile beneath this home directory, preserving sign-ins, cookies, plugins, subscriptions, settings and downloads across rebuilds. Keep this directory when rebuilding or changing the base image.

## Display backend

The image selects Selkies' headless Wayland backend with Xwayland available for X11 applications. Selkies' window manager launches Grayjay as the only application, maximizes it, and restarts it if it exits. The autostart wrapper imports the authoritative session environment from `/config/.XDG/selkies-session-env.json` before launching Grayjay. This supplies the correct Xwayland display and session D-Bus/Wayland settings to Grayjay's embedded CEF browser engine. Browser-driven display sizing is handled by Selkies.

Grayjay writes a launch marker, logs and its CEF cache beside its executable under `/opt/grayjay`. The image makes that application directory writable at runtime so it works with the configurable LinuxServer `PUID`/`PGID`.

## Base image

The default base is `ghcr.io/linuxserver/baseimage-selkies:arch`. The base-image tag is configurable through `SELKIES_BASE_IMAGE` in `.env`. LinuxServer maintains separate distro tags rather than a floating `latest` tag; review upstream changes before intentionally updating the base.
