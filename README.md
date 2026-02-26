# 🌐 Rancher Ecosystem Project

Proyek ini merupakan ekosistem manajemen infrastruktur berbasis **Rancher** yang dijalankan di atas **Docker**. Fokus utama saat ini adalah menyediakan platform **Rancher Management** yang stabil, *stateful*, dan mudah dikelola untuk orkestrasi cluster Kubernetes.

---

## 🏗️ Arsitektur Proyek

Ekosistem ini dirancang untuk kemudahan operasional (Day 2 Operations) dengan komponen utama sebagai berikut:

| Komponen | Deskripsi | Status |
| :--- | :--- | :--- |
| **Rancher Server** | Core Management UI & Backend (Docker Stateful) | ✅ Active |
| **Caddy Server** | Reverse Proxy & SSL Automation (Auto HTTPS) | ✅ Active |
| **Backup System** | Script otomatisasi cadangan data volume | ✅ Ready |
| **Kernel Prep** | Script optimasi host kernel untuk K3s/Rancher | ✅ Ready |

---

## 📂 Struktur Direktori

```text
.
├── docker/                 # Konfigurasi Utama Rancher Management
│   ├── backups/            # Penyimpanan file tarball backup
│   ├── docker-compose.yaml # Definisi stack Rancher & Caddy
│   ├── Caddyfile           # Konfigurasi Reverse Proxy & Domain
│   ├── setup-rancher-*.sh  # Helper: Persiapan Modul Kernel
│   ├── rancher-backup.sh   # Helper: Script Backup Data
│   └── rancher-restore.sh  # Helper: Script Restore Data
└── README.md               # Dokumentasi Utama (File ini)
```

---

## 🚀 Panduan Operasional

Detail instruksi untuk setiap bagian dapat ditemukan pada file dokumentasi spesifik di dalam direktori `docker/`:

1.  **[Setup & Deployment](./docker/README.md)**
    *   Cara menjalankan stack menggunakan Docker Compose.
    *   Persiapan modul kernel yang didefinisikan di `setup-rancher-modules.sh`.
    *   Troubleshooting masalah umum (iptables, etcd loop).

2.  **[Backup & Disaster Recovery](./docker/README_BACKUP.md)**
    *   Panduan melakukan backup rutin data Rancher.
    *   Prosedur pemulihan (restore) jika terjadi kegagalan sistem.

3.  **[Service Exposure & Domain](./docker/README_EXPOSURE.md)**
    *   Cara mengekspos service Kubernetes (NodePort) ke domain publik.
    *   Konfigurasi Caddy untuk handling SSL otomatis.

---

## 🛠️ Persiapan Sistem (Quick Start)

Sebelum memulai, pastikan modul kernel host sudah siap:

```bash
cd docker
sudo ./setup-rancher-modules.sh
docker compose up -d
```

---

## 📈 Roadmap / Mendatang
- [ ] Integrasi Monitoring (Prometheus/Grafana).
- [ ] Setup Downstream Cluster otomatis via Terraform.
- [ ] Centralized Logging untuk container Rancher.

---
**Created by:** Antigravity AI for USER.
**Last Updated:** 2026-02-26
