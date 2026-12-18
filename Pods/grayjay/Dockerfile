# Grayjay Desktop streamed directly to the browser by Selkies.
# Selkies owns the display, Wayland compositor, input and streaming stack.
ARG SELKIES_VERSION=2.3.0
ARG DISTRIB_FLAVOR=debiantrixie
FROM ghcr.io/selkies-project/selkies/base:${SELKIES_VERSION}-${DISTRIB_FLAVOR}

USER 0
SHELL ["/bin/sh", "-c"]
RUN selkies-privileged-files release

# The Selkies base image is intentionally rootless. Use its documented
# fakeroot package-install bracket so Debian can update setuid package files.
USER 1000
SHELL ["/usr/bin/fakeroot", "--", "/bin/sh", "-c"]
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      ca-certificates curl unzip xdg-utils fonts-liberation at-spi2-core \
      libgtk-3-0t64 libnss3 libasound2t64 libnotify4 libsecret-1-0 \
      libayatana-appindicator3-1 \
      libx11-6 libxcomposite1 libxcursor1 libxdamage1 libxext6 \
      libxi6 libxrandr2 libxss1 libxtst6 libxfixes3 libxrender1 \
      libdrm2 libgbm1 libxkbcommon0 libatspi2.0-0t64 \
      libegl1 libgl1 libfontconfig1 libfreetype6 \
      libglib2.0-0t64 libdbus-1-3 libexpat1 libstdc++6 libgcc-s1 \
      libpango-1.0-0 libcairo2 libatk1.0-0t64 libatk-bridge2.0-0t64 \
      libcups2t64 && \
    rm -rf /var/lib/apt/lists/*

USER 0
SHELL ["/bin/sh", "-c"]
RUN selkies-privileged-files restore

USER 1000
SHELL ["/bin/sh", "-c"]

# Fetch the official Grayjay Linux x64 desktop release.
RUN set -eux; \
    mkdir -p /opt/grayjay /tmp/grayjay; \
    curl --fail --location --retry 3 \
      "https://updater.grayjay.app/Apps/Grayjay.Desktop/Grayjay.Desktop-linux-x64.zip" \
      --output /tmp/grayjay.zip; \
    unzip -q /tmp/grayjay.zip -d /tmp/grayjay; \
    APP_DIR="$(find /tmp/grayjay -mindepth 1 -maxdepth 1 -type d -print -quit)"; \
    test -n "$APP_DIR"; \
    cp -a "$APP_DIR/." /opt/grayjay/; \
    chmod +x /opt/grayjay/Grayjay; \
    rm -rf /tmp/grayjay /tmp/grayjay.zip

# Selkies uses the backend-specific autostart path. Install both so the same
# image works if its backend chooses Wayland/labwc or X11/Openbox.
COPY --chown=1000:1000 grayjay-autostart.sh /etc/xdg/openbox/autostart
COPY --chown=1000:1000 grayjay-autostart.sh /etc/xdg/labwc/autostart
RUN chmod 0755 /etc/xdg/openbox/autostart /etc/xdg/labwc/autostart

ENV HOME=/config \
    XDG_CONFIG_HOME=/config/.config \
    XDG_DATA_HOME=/config/.local/share \
    XDG_CACHE_HOME=/config/.cache \
    SELKIES_PORT=8080 \
    SELKIES_WAYLAND=true \
    SELKIES_WM=true \
    SELKIES_DESKTOP=false|locked \
    SELKIES_WM_MAXIMIZE=locked \
    SELKIES_APP_RESTART=true \
    SELKIES_ENABLE_HTTPS=false \
    SELKIES_QUARANTINE_XDG=off

EXPOSE 8080
WORKDIR /config
