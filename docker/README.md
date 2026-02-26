# Rancher Management Setup

This repository contains the configuration to run Rancher Management via Docker Compose, utilizing Caddy as a reverse proxy.

## Requirements

Before starting the setup, ensure your system meets the following requirements:

- **Docker:** Installed and running on the host system.
- **Docker Compose:** Installed on the host system.
- **DNS Resolution:** You must resolve the domain `k8s.local` to your host's IP address. For local development, you can add an entry to your `/etc/hosts` file:
  ```text
  127.0.0.1 k8s.local
  ```

## Topology

The infrastructure runs entirely within Docker and consists of two containers operating in an isolated bridge network (`rancher-network`):

1. **Rancher Server (`rancher`):**
   - The core Rancher management component.
   - Bootstraps with a default admin password: `admin` (change this on first login).
   - Listens on internal port 80/443 within the Docker network (no ports exposed directly to the host).
   - Volume persistence mapped directly to the host (`/var/rancher/rancher`).

2. **Caddy Reverse Proxy (`caddy`):**
   - Acts as the main entry point to the system, exposing ports 80 and 443 to the host.
   - Reverse proxies requests directly to `rancher:80`.
   - Automatically manages local, self-signed SSL/TLS certificates for `k8s.local`.
   - Uses relative volume mounts in the `./caddy` subdirectory for its configuration and data persistence.

## How to Run

1. Make sure you are in the project root directory where `docker-compose.yaml` is located.
2. Start the services using Docker Compose:
   ```bash
   docker-compose up -d
   ```
3. Open a web browser and navigate to `https://k8s.local`. Note: Since Caddy issues a local, self-signed certificate, your browser will likely show an SSL warning. You can safely proceed/bypass this warning in your test environment.

## Directories

- `docker-compose.yaml`: Main infrastructure declaration file.
- `Caddyfile`: Reverse proxy rules for Caddy.
- `setup-rancher-modules.sh`: Bash script to prepare host kernel for Rancher/K3s.

## Troubleshooting & Common Issues

During setup, you might encounter several issues related to the host kernel or Rancher's internal state. Below are the documented issues and their solutions.

### 1. Missing Kernel Modules (k3s Failure)
**Symptom:**
Rancher container keeps restarting. Logs show:
`kube-proxy exited: iptables is not available on this host` or `Table does not exist (do you need to insmod?)`.

**Cause:**
Rancher runs an internal K3s cluster which requires specific kernel modules (`br_netfilter`, `iptable_nat`, `overlay`) to be loaded on the host machine.

**Solution:**
Run the provided helper script as root to load the modules and set persistence:
```bash
chmod +x setup-rancher-modules.sh
sudo ./setup-rancher-modules.sh
```

### 2. Etcd Reset Loop (reset-flag)
**Symptom:**
Logs show: `Managed etcd cluster membership was previously reset, please remove the cluster-reset flag and start k3s normally.`

**Cause:**
After a failed initialization or manual reset, K3s creates a safety file at `/var/lib/rancher/k3s/server/db/reset-flag` that prevents it from starting until manually cleared.

**Solution:**
Delete the flag file from the volume and restart:
```bash
# Delete the file using a temporary alpine container
docker run --rm -v rancher_rancher-data:/var/lib/rancher alpine rm -f /var/lib/rancher/k3s/server/db/reset-flag

# Restart the stack
docker compose down
docker compose up -d
```
*(Note: Replace `rancher_rancher-data` with the actual volume name if different, check with `docker volume ls`).*

### 3. Caddy TLS Internal Error
**Symptom:**
`curl` or browser returns `TLS alert internal error` or `SSL_ERROR_INTERNAL_ERROR_ALERT`.

**Cause:**
This usually happens when Caddy is running but the backend (Rancher) is down or restarting. Caddy cannot complete the handshake because the upstream service is unreachable.

**Solution:**
Check Rancher health first (`docker compose logs -f rancher`). Once Rancher is fully started (logs show `Rancher version v... is starting`), Caddy will automatically recover.
