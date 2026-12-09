# System (host config)

Not containers - files for the host itself. Install paths are in the header of each file.

## Cockpit over Tailscale
```bash
sudo install -Dm644 System/Config/cockpit/cockpit.conf /etc/cockpit/cockpit.conf
sudo install -Dm644 System/Config/cockpit/cockpit.socket.d/listen-localhost.conf /etc/systemd/system/cockpit.socket.d/listen-localhost.conf
# edit the hostname in /etc/cockpit/cockpit.conf first
sudo systemctl daemon-reload
sudo systemctl enable --now cockpit.socket
sudo systemctl restart cockpit.socket
```
Publish it with the serve script below, then open `https://cockpit.<tailnet>.ts.net`. If the page loads but login loops or the websocket fails, the `Origins` hostname doesn't match the URL in your browser.


## Tailscale serve for all services
`System/tailscale-serve.sh` holds one table (`ENTRIES`) of services; add a line there for a new one.
```bash
sudo install -Dm755 System/tailscale-serve.sh /var/lydsrv/System/tailscale-serve.sh
/var/lydsrv/System/tailscale-serve.sh list           # show the table
DRY_RUN=1 /var/lydsrv/System/tailscale-serve.sh up   # preview commands
/var/lydsrv/System/tailscale-serve.sh up             # apply all (or: up jellyfin immich)
/var/lydsrv/System/tailscale-serve.sh down notesnook-s3
/var/lydsrv/System/tailscale-serve.sh status

# optional: apply at every boot
sudo install -Dm644 System/systemd/tailscale-serve.service /etc/systemd/system/tailscale-serve.service
sudo systemctl daemon-reload && sudo systemctl enable --now tailscale-serve.service
```
`svc` entries need `svc:<name>` defined in the Tailscale admin console (Services) with this node allowed to host it.
