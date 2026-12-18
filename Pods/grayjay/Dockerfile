# Minimal Arch Linux kiosk for Grayjay Desktop.
# No KDE, Webtop, full desktop session, or browser-based desktop environment.
FROM archlinux:latest

ENV DISPLAY=:0 \
    HOME=/config \
    XDG_RUNTIME_DIR=/tmp/runtime-grayjay

RUN pacman -Syu --noconfirm archlinux-keyring && \
    pacman -S --noconfirm --needed \
      ca-certificates curl unzip python-pip \
      tigervnc openbox \
      dbus gtk3 nss alsa-lib libnotify libsecret libappindicator-gtk3 \
      libx11 libxcomposite libxcursor libxdamage libxext libxi \
      libxrandr libxss libxtst libdrm mesa \
      cups xdg-utils at-spi2-core libxkbcommon ttf-liberation && \
    python -m pip install --no-cache-dir --break-system-packages websockify && \
    pacman -Scc --noconfirm

# noVNC is distributed upstream as a static web client; websockify is installed
# from PyPI because neither component is packaged in the official Arch repos.
RUN set -eux; \
    curl --fail --location --retry 3 \
      "https://github.com/novnc/noVNC/archive/refs/tags/v1.7.0.zip" \
      --output /tmp/novnc.zip; \
    unzip -q /tmp/novnc.zip -d /opt; \
    mv /opt/noVNC-1.7.0 /opt/noVNC; \
    rm -f /tmp/novnc.zip; \
    printf '%s\\n' \
      '<!DOCTYPE html>' \
      '<html><head><meta charset="UTF-8">' \
      '<meta http-equiv="refresh" content="0; url=/vnc.html?resize=remote">' \
      '<script>window.location.replace("/vnc.html?resize=remote");</script>' \
      '</head><body>Opening Grayjay...</body></html>' \
      > /opt/noVNC/index.html; \
    printf '%s\\n' '{' '  "resize": "remote"' '}' \
      > /opt/noVNC/mandatory.json

# Fetch the official Linux x64 desktop release.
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

COPY grayjay-kiosk.sh /usr/local/bin/grayjay-kiosk
RUN chmod 0755 /usr/local/bin/grayjay-kiosk

EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/grayjay-kiosk"]
