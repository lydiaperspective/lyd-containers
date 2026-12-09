# System (host config)

Not containers - files for the host itself. Install paths are in the header of each file.

## Cockpit over Tailscale
```bash
sudo install -Dm644 System/Config/cockpit/cockpit.conf /etc/cockpit/cockpit.conf
sudo install -Dm644 System/Config/cockpit/cockpit.socket.d/listen-localhost.conf /etc/systemd/system/cockpit.socket.d/listen-localhost.conf
sudo install -Dm644 System/systemd/tailscale-serve-cockpit.service /etc/systemd/system/tailscale-serve-cockpit.service
# edit the hostname in /etc/cockpit/cockpit.conf first
sudo systemctl daemon-reload
sudo systemctl enable --now cockpit.socket tailscale-serve-cockpit.service
sudo systemctl restart cockpit.socket
```
Then open `https://cockpit.<tailnet>.ts.net`. If the page loads but login loops or the websocket fails, the `Origins` hostname doesn't match the URL in your browser.

On Fedora Atomic, `/usr/bin/tailscale` may be elsewhere (`which tailscale`) - adjust the unit's ExecStart.
