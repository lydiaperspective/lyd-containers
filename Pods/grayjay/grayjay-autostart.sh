#!/bin/sh
# Launch Grayjay as the only application in the Selkies session.
# The Selkies window manager maximizes its window and restarts it if it exits.
exec /opt/grayjay/Grayjay --no-sandbox --disable-dev-shm-usage --fullscreen
