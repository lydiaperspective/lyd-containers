# Grayjay Desktop streamed to the browser by LinuxServer Selkies on Arch Linux.
ARG SELKIES_BASE_IMAGE=ghcr.io/linuxserver/baseimage-selkies:arch
FROM ${SELKIES_BASE_IMAGE}

USER root
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Electron runtime libraries and the tools needed to install Grayjay.
RUN pacman -Syu --noconfirm --needed \
      ca-certificates curl unzip xdg-utils ttf-liberation \
      at-spi2-core gtk3 nss alsa-lib libnotify libsecret \
      libx11 libxcomposite libxcursor libxdamage libxext libxi \
      libxrandr libxss libxtst libxfixes libxrender libdrm \
      mesa libxkbcommon libxkbcommon-x11 fontconfig freetype2 \
      glib2 dbus expat gcc-libs pango cairo atk cups libglvnd \
      libpulse && \
    pacman -Scc --noconfirm && \
    rm -rf /var/cache/pacman/pkg/* /tmp/*

# Install the official Grayjay Linux x64 desktop release.
RUN set -eux; \
    install -d -m 0755 /opt/grayjay /tmp/grayjay; \
    curl --fail --location --retry 3 \
      "https://updater.grayjay.app/Apps/Grayjay.Desktop/Grayjay.Desktop-linux-x64.zip" \
      --output /tmp/grayjay.zip; \
    unzip -q /tmp/grayjay.zip -d /tmp/grayjay; \
    APP_DIR="$(find /tmp/grayjay -mindepth 1 -maxdepth 1 -type d -print -quit)"; \
    test -n "$APP_DIR"; \
    cp -a "$APP_DIR/." /opt/grayjay/; \
    test -x /opt/grayjay/Grayjay || chmod 0755 /opt/grayjay/Grayjay; \
    # Grayjay writes its launch marker, logs and CEF cache beside the executable. \
    # PUID/PGID are selected at runtime, so keep this app-private directory writable \
    # regardless of the runtime UID configured by LinuxServer. \
    chmod -R a+rwX /opt/grayjay; \
    rm -rf /tmp/grayjay /tmp/grayjay.zip

# LinuxServer's Selkies base copies these defaults into /config on first start.
COPY root/ /
RUN chmod 0755 /defaults/autostart /defaults/autostart_wayland

ENV TITLE="Grayjay" \
    PIXELFLUX_WAYLAND=true \
    SELKIES_WM=true \
    SELKIES_DESKTOP="false|locked" \
    SELKIES_WM_MAXIMIZE="true|locked" \
    SELKIES_APP_RESTART=true \
    SELKIES_QUARANTINE_XDG=off

EXPOSE 3000 3001
VOLUME /config
