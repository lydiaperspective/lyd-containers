# Grayjay Desktop in a persistent, browser-accessible KDE desktop.
# Update GRAYJAY_VERSION in .env.example / .env when a new desktop release is available.
FROM ghcr.io/linuxserver/webtop:fedora-kde

ARG GRAYJAY_VERSION=25

USER root

RUN dnf install -y \
      ca-certificates curl unzip \
      gtk3 nss alsa-lib libnotify libsecret \
      libX11 libXcomposite libXcursor libXdamage libXext libXi \
      libXrandr libXScrnSaver libXtst libdrm mesa-libgbm \
      cups-libs xdg-utils at-spi2-core libxkbcommon \
    && dnf clean all

RUN set -eux; \
    mkdir -p /opt/grayjay /tmp/grayjay; \
    curl --fail --location --retry 3 \
      "https://updater.grayjay.app/Apps/Grayjay.Desktop/${GRAYJAY_VERSION}/Grayjay.Desktop-linux-x64-v${GRAYJAY_VERSION}.zip" \
      --output /tmp/grayjay.zip; \
    unzip -q /tmp/grayjay.zip -d /tmp/grayjay; \
    cp -a "/tmp/grayjay/Grayjay.Desktop-linux-x64-v${GRAYJAY_VERSION}/." /opt/grayjay/; \
    chmod +x /opt/grayjay/Grayjay; \
    rm -rf /tmp/grayjay /tmp/grayjay.zip

RUN cat > /usr/local/bin/grayjay <<'EOF'
#!/usr/bin/env bash
cd /opt/grayjay
exec ./Grayjay --no-sandbox --disable-dev-shm-usage "$@"
EOF
RUN chmod 0755 /usr/local/bin/grayjay

# Start Grayjay automatically when the Webtop desktop session starts.
RUN mkdir -p /etc/xdg/autostart
COPY grayjay.desktop /etc/xdg/autostart/grayjay.desktop

ENV HOME=/config
