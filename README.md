# 🌐 Rancher Ecosystem Project

Proyek ini merupakan ekosistem manajemen infrastruktur berbasis **Rancher** yang dijalankan di atas **Docker**. Fokus utama saat ini adalah menyediakan platform **Rancher Management** yang stabil, *stateful*, dan mudah dikelola untuk orkestrasi cluster Kubernetes.

---

## 🏗️ Arsitektur Proyek

Ekosistem ini dirancang untuk kemudahan operasional (Day 2 Operations) dan telah dipisahkan menjadi dua layanan utama yang terhubung dalam satu jaringan virtual Docker yang sama (`rancher-shared-net`). Komponen utamanya adalah:

| Komponen | Deskripsi | Status |
| :--- | :--- | :--- |
| **Rancher Server** | Core Management UI & Backend (Docker Stateful) | ✅ Active |
| **Caddy Server** | Reverse Proxy & SSL Automation (Auto HTTPS) | ✅ Active |

---

## 📂 Struktur Direktori

```text
.
├── caddy/                  # Konfigurasi Reverse Proxy (Caddy)
│   ├── docker-compose.yaml # Definisi stack Caddy
│   └── Caddyfile           # Konfigurasi domain dan reverse proxy
├── rancher/                # Konfigurasi Rancher Management
│   ├── .env                # File environment (e.g. CATTLE_BOOTSTRAP_PASSWORD)
│   └── docker-compose.yaml # Definisi stack Rancher
└── README.md               # Dokumentasi Utama (File ini)
```

---

## 🚀 Panduan Operasional

Detail instruksi untuk setiap bagian dapat ditemukan pada file dokumentasi spesifik di masing-masing direktori:

1.  **[Rancher Setup](./rancher/README.md)**
    *   Cara menjalankan Rancher Server.
    *   Konfigurasi environment variable.

2.  **[Caddy Setup](./caddy/README.md)**
    *   Cara menjalankan Caddy Server.
    *   Konfigurasi routing ke layanan di dalam network.

---

## 🛠️ Persiapan Sistem (Quick Start)

Untuk memulai keseluruhan stack, ikuti langkah-langkah berikut:

**1. Menjalankan Rancher Server**
```bash
cd rancher
# Pastikan file .env sudah disesuaikan
docker compose up -d
```

**2. Menjalankan Caddy Server**
```bash
cd ../caddy
# Pastikan Caddyfile sudah disesuaikan
docker compose up -d
```

---

## 📈 Roadmap / Mendatang
- [ ] Integrasi Monitoring (Prometheus/Grafana).
- [ ] Setup Downstream Cluster otomatis via Terraform.
- [ ] Centralized Logging untuk container Rancher.

---
**Created by:** Antigravity AI for USER.
**Last Updated:** 2026-02-27
