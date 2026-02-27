# 🌐 Caddy Server Setup

This directory contains the configuration to run Caddy Server via Docker Compose as a reverse proxy for Rancher Management.

---

## 🏗️ Requirements
Before starting the setup, ensure your system meets the following requirements:
- **Docker & Docker Compose:** Installed and running on the host system.
- **Rancher Backend:** The `rancher` container in the `../rancher` directory MUST be running first.
- **Network:** The `rancher-shared-net` bridge network must be available (created by the Rancher stack).

---

## 🛠️ Configuration

### Port Mapping
Caddy acts as the entry point for the host system, exposing HTTP (`80`) and HTTPS (`443`) ports directly to the host machine.

### Caddyfile Configuration
The reverse proxy logic is configured within `Caddyfile`. Edit this file to add or modify domains.

By default, the Caddyfile contains routes such as:
```caddy
k8s.local {
    reverse_proxy rancher:80
    tls internal
    encode gzip
}
```
*Note: Using `tls internal` generates local self-signed certificates. Your browser may show an SSL warning on your first visit.*

### Network & IP Settings
Caddy is deployed on the `rancher-shared-net` with a static IP `172.20.0.3` to communicate securely with Rancher backend services.

---

## 🚀 How to Run

1. Ensure you have started the Rancher stack in `../rancher` first.
2. Edit `Caddyfile` for your specific hostnames if necessary.
3. Start the service:
   ```bash
   docker compose up -d
   ```
4. Access Rancher via your browser, e.g., `https://k8s.local`.

---

## 💡 Troubleshooting

### Error: network rancher-shared-net declared as external, but could not be found
This happens if you attempt to start Caddy before the Rancher network is created. Start the Rancher docker compose in the `rancher` directory first.

### SSL / Connection Issues
If `curl` or browser returns a `TLS alert internal error`, ensuring Rancher is fully initialized and reachable from the Caddy container.
