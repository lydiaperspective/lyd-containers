#!/usr/bin/env bash
set -Eeuo pipefail

export DISPLAY="${DISPLAY:-:0}"
export HOME="${HOME:-/config}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/runtime-grayjay}"

mkdir -p "$HOME" "$XDG_RUNTIME_DIR"
chmod 0700 "$XDG_RUNTIME_DIR"

cleanup() {
  jobs -pr | xargs -r kill 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# A single virtual X display, a tiny window manager, and Grayjay fullscreen.
Xvfb "$DISPLAY" -screen 0 1920x1080x24 -ac -nolisten tcp &
sleep 1
openbox --sm-disable &
sleep 1

# Serve only the Grayjay kiosk display in the browser, not a general desktop.
x11vnc -display "$DISPLAY" -forever -shared -nopw -localhost -rfbport 5900 &
sleep 1
websockify --web=/usr/share/novnc 3000 127.0.0.1:5900 &
sleep 1

cd /opt/grayjay
exec dbus-run-session -- ./Grayjay --no-sandbox --disable-dev-shm-usage --fullscreen
