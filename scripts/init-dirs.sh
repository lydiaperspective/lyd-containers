#!/usr/bin/env bash
# Creates the /var/lydsrv folder tree for the services in this repo and installs
# compose files, Dockerfiles, .env templates and configs. Never overwrites existing files.
# Usage: scripts/init-dirs.sh [service ...]     (default: all)
set -euo pipefail

LYDSRV="${LYDSRV:-/var/lydsrv}"
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ALL=(audiobookshelf nextcloud jellyfin notesnook immich filebrowser reactive-resume grayjay)
SERVICES=("${@:-${ALL[@]}}")

# Per-service data folders (relative to $LYDSRV)
declare -A DIRS=(
  [audiobookshelf]="Storage/audiobookshelf/config Storage/audiobookshelf/metadata Backups/audiobookshelf Media/audiobooks Media/podcasts"
  [nextcloud]="Config/nextcloud/config Storage/nextcloud/html Storage/nextcloud/data Storage/nextcloud/postgres Backups/nextcloud"
  [jellyfin]="Config/jellyfin Storage/jellyfin/data Storage/jellyfin/cache Media"
  [notesnook]="Storage/notesnook/db Storage/notesnook/s3 Storage/notesnook/themes Backups/notesnook"
  [filebrowser]="Config/filebrowser Storage/filebrowser/data Backups/filebrowser"
  [reactive-resume]="Storage/reactive-resume/postgres Storage/reactive-resume/redis Storage/reactive-resume/seaweedfs Storage/reactive-resume/data Backups/reactive-resume"
  [immich]="Pictures/immich/library Storage/immich/postgres Storage/immich/model-cache Backups/immich"
  [grayjay]="Storage/grayjay/config"
)

for svc in "${SERVICES[@]}"; do
  [[ -n "${DIRS[$svc]:-}" ]] || { echo "unknown service: $svc" >&2; exit 1; }
  echo "==> $svc"
  for d in ${DIRS[$svc]}; do mkdir -p "$LYDSRV/$d"; done
  mkdir -p "$LYDSRV/Pods/$svc"
  for f in compose.yml .env.example Dockerfile grayjay.desktop; do
    if [[ -f "$REPO/Pods/$svc/$f" && ! -e "$LYDSRV/Pods/$svc/$f" ]]; then
      cp "$REPO/Pods/$svc/$f" "$LYDSRV/Pods/$svc/$f"
    fi
  done
  [[ -f "$LYDSRV/Pods/$svc/.env" ]] || { cp "$REPO/Pods/$svc/.env.example" "$LYDSRV/Pods/$svc/.env"; chmod 600 "$LYDSRV/Pods/$svc/.env"; echo "    created .env - edit it before 'up'"; }
  if [[ -d "$REPO/Config/$svc" ]]; then
    while IFS= read -r -d '' f; do
      rel="${f#"$REPO/Config/$svc/"}"
      [[ -e "$LYDSRV/Config/$svc/$rel" ]] || { mkdir -p "$(dirname "$LYDSRV/Config/$svc/$rel")"; cp "$f" "$LYDSRV/Config/$svc/$rel"; }
    done < <(find "$REPO/Config/$svc" -type f -print0)
  fi
done
echo "Done. Next: edit each Pods/<svc>/.env, then 'podman-compose up -d' in that folder."
