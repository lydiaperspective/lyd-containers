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

# TigerVNC provides both the virtual X display and VNC server. Unlike the
# previous Xvfb + x11vnc combination, it supports noVNC remote desktop resizing.
Xvnc "$DISPLAY" -geometry 1920x1080 -depth 24 \
  -localhost -rfbport 5900 -SecurityTypes None &
sleep 2

openbox --sm-disable &
sleep 1

# Keep the VNC endpoint private to the container; expose only the noVNC web UI.
websockify --web=/opt/noVNC 3000 127.0.0.1:5900 &
sleep 1

cd /opt/grayjay
exec dbus-run-session -- ./Grayjay --no-sandbox --disable-dev-shm-usage --fullscreen
