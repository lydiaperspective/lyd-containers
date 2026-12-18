# lyd-containers

Compose files, Dockerfiles, `.env` templates and configs for the lyd-opti server (rootless podman, `podman-compose`).
The repo mirrors the server's standard folder layout under `/var/lydsrv`:

| Folder    | Purpose                                            |
|-----------|----------------------------------------------------|
| `Pods/`   | compose files and build contexts (`Pods/<service>/`) |
| `Config/` | container config files (`Config/<service>/...`)    |
| `Storage/`| persistent data & databases (`Storage/<service>/<name>`) |
| `Media/`, `Pictures/`, `Backups/`, `System/` | libraries, photo uploads, dumps, host config |

Only `Pods/` and `Config/` live in this repo; `Storage/` etc. are created on the server by `scripts/init-dirs.sh`.

## Services

| Service | Folder | Default port (localhost) | Notes |
|---|---|---|---|
| Audiobookshelf | `Pods/audiobookshelf` | 13378 | runs as uid 1000 / gid 1000 (keep-id) |
| Nextcloud | `Pods/nextcloud` | 8080 | Postgres + Redis + cron, 25G uploads |
| Jellyfin | `Pods/jellyfin` | 8096 | Media mounted read-only |
| Notesnook | `Pods/notesnook` | 5264 8264 7264 6264 9000 | Mongo + Silo (S3) + sync/identity/SSE/monograph |
| FileBrowser Quantum | `Pods/filebrowser` | 8090 | `/var/lydsrv` as one source, running as lydia |
| Reactive Resume | `Pods/reactive-resume` | 3000 | Postgres + Redis + SeaweedFS (S3); AI provider settings in `.env` |
| Immich | `Pods/immich` | 2283 | Postgres (vectorchord) + ML + Valkey |
| Grayjay Desktop | `Pods/grayjay` | 3001 HTTPS / 3000 proxy | KDE desktop in Webtop; Grayjay profile and logins persist in `Storage/grayjay/config` |

## Setup

```bash
git clone https://github.com/lydiaperspective/lyd-containers && cd lyd-containers
scripts/init-dirs.sh              # or: scripts/init-dirs.sh immich jellyfin
$EDITOR /var/lydsrv/Pods/<service>/.env
cd /var/lydsrv/Pods/<service> && podman-compose up -d
```

Grayjay needs an image build on first start:

```bash
cd /var/lydsrv/Pods/grayjay
podman-compose up -d --build
```

The Dockerfile downloads the current Linux x64 desktop build from Grayjay's official download endpoint. Open the desktop locally at `https://127.0.0.1:3001` and accept Webtop's self-signed certificate, or point Tailscale Serve at `http://127.0.0.1:3000` so TLS is provided by Tailscale. Do not expose Webtop directly to the public internet. Set `WEBTOP_USER` and `WEBTOP_PASSWORD` in `.env` to enable its optional basic authentication before sharing access.

The full Webtop home is persisted under `Storage/grayjay/config`, including Grayjay's profile, source plugins, sign-in sessions, subscriptions and settings. Keep this directory intact to retain logins between container rebuilds.

`init-dirs.sh` never overwrites existing compose files, Dockerfiles, `.env` files or configs.

## Conventions

- Ports bind to `127.0.0.1` by default (`BIND_ADDRESS`) so Tailscale serve can own the tailnet-facing ports. Set `0.0.0.0` for LAN access.
- Bind mounts use `:Z` (private) or `:z` (shared, e.g. Media) for SELinux on Fedora Atomic.
- Services that read your media (Jellyfin, Audiobookshelf) use `userns_mode: keep-id` + `user: 1000:1000` so no folder permissions need changing. Databases/apps that start as root inside the container (Postgres, Mongo, Nextcloud, Immich) end up owned by a sub-uid on the host - that's normal for rootless podman.
- Real `.env` files are git-ignored; only `.env.example` is committed.
