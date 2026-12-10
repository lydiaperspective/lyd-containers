#!/usr/bin/env bash
# Publishes the local services over Tailscale.   -> /var/lydsrv/System/tailscale-serve.sh
#
# Usage: tailscale-serve.sh [up|down|status|list] [name ...]
#   up      (default) apply every entry below, or only the named ones
#   down    remove every entry below, or only the named ones
#   status  show `tailscale serve status`
#   list    print the table
#   DRY_RUN=1 prints the commands instead of running them.
#
# ADD A SERVICE: add one line to ENTRIES.  Format:   mode  name  https-port  local-port
#   svc   Tailscale Service  -> https://<name>.<tailnet>.ts.net  (needs svc:<name> defined in the admin console)
#         https-port is usually 443
#   port  this node's own name -> https://<node>.<tailnet>.ts.net:<https-port>
# Local targets are always http://127.0.0.1:<local-port> (compose files bind to localhost by default).

ENTRIES=(
  # mode  name            https  local
  "svc    jellyfin        443    8096"
  "svc    immich          443    2283"
  "svc    nextcloud       443    8080"
  "svc    audiobookshelf  443    13378"
  "svc    cockpit         443    9090"
  "svc    files           443    8090"
  "svc    resume          443    3000"
  # Notesnook clients use fixed ports on the node's own name
  "port   notesnook-api   5264   5264"
  "port   notesnook-auth  8264   8264"
  "port   notesnook-sse   7264   7264"
  "port   notesnook-mono  6264   6264"
  "port   notesnook-s3    9000   9000"
)

TS="${TAILSCALE:-tailscale}"
run() { if [[ -n "${DRY_RUN:-}" ]]; then echo "+ $*"; else "$@"; fi; }

action="${1:-up}"; shift || true
want=("$@")

selected() {  # is $1 in the requested names (or no filter given)?
  [[ ${#want[@]} -eq 0 ]] && return 0
  local w; for w in "${want[@]}"; do [[ "$w" == "$1" ]] && return 0; done; return 1
}

case "$action" in
  status) exec "$TS" serve status ;;
  list)   printf '%s\n' "${ENTRIES[@]}"; exit 0 ;;
  up|down) ;;
  *) echo "usage: $0 [up|down|status|list] [name ...]" >&2; exit 2 ;;
esac

rc=0
for entry in "${ENTRIES[@]}"; do
  read -r mode name https local <<<"$entry"
  selected "$name" || continue
  target="http://127.0.0.1:$local"
  echo "==> $action $name ($mode, :$https -> $target)"
  case "$mode:$action" in
    svc:up)    run "$TS" serve --bg --service="svc:$name" --https="$https" "$target" || rc=1 ;;
    svc:down)  run "$TS" serve clear "svc:$name" || rc=1 ;;
    port:up)   run "$TS" serve --bg --https="$https" "$target" || rc=1 ;;
    port:down) run "$TS" serve --https="$https" off || rc=1 ;;
    *) echo "unknown mode '$mode' for $name" >&2; rc=1 ;;
  esac
done
exit $rc
