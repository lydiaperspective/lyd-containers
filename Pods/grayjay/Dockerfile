# Grayjay Desktop in a persistent, browser-accessible KDE desktop.
FROM lscr.io/linuxserver/webtop:fedora-kde

USER root

RUN dnf install -y \
      ca-certificates curl unzip \
      gtk3 nss alsa-lib libnotify libsecret libappindicator-gtk3 \
      libX11 libXcomposite libXcursor libXdamage libXext libXi \
      libXrandr libXScrnSaver libXtst libdrm mesa-libgbm \
      cups-libs xdg-utils at-spi2-core libxkbcommon \
    && dnf clean all

# Use the official Linux x64 download link, which redirects to the current release.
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

RUN cat > /usr/local/bin/grayjay <<'EOF'
#!/usr/bin/env bash
cd /opt/grayjay
exec ./Grayjay --no-sandbox --disable-dev-shm-usage --fullscreen "$@"
EOF
RUN chmod 0755 /usr/local/bin/grayjay

RUN mkdir -p /etc/xdg/autostart
COPY grayjay.desktop /etc/xdg/autostart/grayjay.desktop

ENV HOME=/config
