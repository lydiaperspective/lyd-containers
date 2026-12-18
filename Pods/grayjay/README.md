# Grayjay Desktop (Arch Linux + Selkies)

Grayjay runs as a single application in a headless Wayland session and is streamed directly to a browser by [LinuxServer Selkies](https://docs.linuxserver.io/selkies/). The base image is Arch Linux, with the Selkies compositor, window manager, streaming server and browser client already provided. NoVNC, TigerVNC, websockify or a full desktop environment are used.

## Setup

1. Copy `.env.example` to `.env`.
2. Set `PASSWORD` in `.env` to a unique, strong password. `CUSTOM_USER` defaults to `grayjay`.
3. Ensure `PUID` and `PGID` match the host account that owns `/var/lydsrv`.
4. Review `SYNC_BIND_ADDRESS` and the host firewall rules (see **Device sync networking** below).
5. Start the container from this directory:

   ```sh
   podman compose up -d --build
   ```

6. Open `http://127.0.0.1:4000` locally, or use the existing Tailscale Serve hostname that proxies to `http://127.0.0.1:4000`.
7. Sign in with the Selkies username and password configured in `.env`.

The container listens on port 3000 internally and is bound to host loopback port 4000 by default. Selkies also exposes an internal HTTPS listener on 3001, but this deployment uses HTTP behind Tailscale Serve, so no second host port is required.

## Device sync networking

Grayjay uses two paths for device synchronization:

- **Relay:** the app makes an outbound TCP connection to `relay.grayjay.app:9000`. No inbound port or router port-forward is needed for relay sync. The relay connection and relay pairing/connection options must be enabled in Grayjay's sync settings on both devices.
- **Direct:** Grayjay listens for peer connections on TCP `12315`. Compose publishes this as host TCP port `12315` (configurable with `SYNC_PORT`) so peers can reach the container through the host. The default bind address is `0.0.0.0`; restrict access with the host firewall to trusted LAN devices and/or `tailscale0`. Do not expose this port to the public internet or add a router port-forward.

The direct port mapping makes the listener reachable through the host, but whether a particular pairing uses direct mode depends on the addresses Grayjay advertises and the route available between the devices. Relay sync remains the reliable option for devices on different networks. Tailscale Serve is an HTTP reverse proxy and does not proxy this raw TCP sync port; a tailnet device must connect to the host's Tailscale address on TCP `12315` for direct sync.

If you only want relay sync, you can set `SYNC_BIND_ADDRESS=127.0.0.1` or remove the direct-sync publication; outbound relay connectivity will still work.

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

The default base is `ghcr.io/linuxserver/baseimage-selkies:arch`. The base-image tag is configurable through `.env`. LinuxServer maintains separate distro tags rather than a floating `latest` tag; review upstream changes before intentionally updating the base.

## Permission Issues Fix:
From within the compose folder:

```sh
podman exec --user 0:0 grayjay chown -R 1000:1000 /opt/grayjay
```

```sh
podman exec --user 1000:1000 grayjay python3 -c '
import json, os
env = os.environ.copy()
env.update(json.load(open("/config/.XDG/selkies-session-env.json")))
os.execvpe("timeout", [
    "timeout", "20s",
    "/opt/grayjay/Grayjay",
    "--no-sandbox",
    "--disable-dev-shm-usage",
    "--fullscreen"
], env)
'
```

The WEBUI should now show GrayJay.
