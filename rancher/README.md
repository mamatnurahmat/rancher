# 🌐 Rancher Management Setup

This directory contains the configuration to run Rancher Management via Docker Compose.

---

## 🏗️ Requirements
Before starting the setup, ensure your system meets the following requirements:
- **Docker & Docker Compose:** Installed and running on the host system.
- **Network:** The `rancher-shared-net` bridge network must be available (will be created automatically if you run `docker compose up -d`).

---

## 🛠️ Configuration

### Environment Variables
Before running Rancher, configure the initial bootstrap password by editing the `.env` file:
```env
CATTLE_BOOTSTRAP_PASSWORD=admin-password-123
```
> **Note:** Change `admin-password-123` to a secure password.

### Network Configuration
Rancher uses a shared network `rancher-shared-net` with subnet `172.20.0.0/16`. The Rancher container is assigned the static IP `172.20.0.2` and runs on port `80` & `443` internally without exposing them directly to the host.

---

## 🚀 How to Run

1. Ensure you are in the `rancher` directory.
2. Edit your `.env` file for your password.
3. Start the service:
   ```bash
   docker compose up -d
   ```
4. Rancher will start initializing. It stores its state within the local `rancher-data` Docker volume.
5. After it's running, you will need to start the Caddy Reverse Proxy (located in `../caddy`) to expose the UI securely.

---

## 🔧 Troubleshooting

### Missing Kernel Modules (Rancher Keeps Restarting)
If logs show `iptables is not available on this host` or similar kernel module errors, you need to prepare the host system.
Run the preparation script from the old setup (if available) or manually load necessary modules: `br_netfilter`, `iptable_nat`, `overlay`.
