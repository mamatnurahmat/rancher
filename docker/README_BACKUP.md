# Rancher Backup & Restore Guide

Panduan ini menjelaskan cara melakukan backup dan restore untuk instalasi Rancher yang dideploy menggunakan Docker Compose. Berdasarkan [Panduan Resmi Rancher v2.13](https://ranchermanager.docs.rancher.com/v2.13/how-to-guides/new-user-guides/backup-restore-and-disaster-recovery/back-up-docker-installed-rancher).

## 1. Backup

Script `rancher-backup.sh` akan menghentikan container Rancher sementara, membuat kompresi tarball dari direktori `/var/lib/rancher`, dan menyimpannya di folder `./backups/`.

### Cara Penggunaan:
1. Pastikan script memiliki izin eksekusi:
   ```bash
   chmod +x rancher-backup.sh
   ```
2. Jalankan script:
   ```bash
   sudo ./rancher-backup.sh
   ```
3. Hasil backup akan berada di folder `backups/` dengan format nama `rancher-data-backup-YYYY-MM-DD_HH-MM-SS.tar.gz`.

---

## 2. Restore

Script `rancher-restore.sh` digunakan untuk mengembalikan data dari file backup yang telah dibuat sebelumnya. **Peringatan: Proses ini akan menghapus data saat ini di container Rancher sebelum mengekstraksi data backup.**

### Cara Penggunaan:
1. Pastikan script memiliki izin eksekusi:
   ```bash
   chmod +x rancher-restore.sh
   ```
2. Jalankan script dengan menyertakan path ke file backup:
   ```bash
   sudo ./rancher-restore.sh ./backups/rancher-data-backup-XXXX.tar.gz
   ```
3. Script akan meminta konfirmasi sebelum melanjutkan. Ketik `y` untuk setuju.

---

## 3. Strategi Disaster Recovery (Rekomendasi)

Untuk keamanan data yang maksimal:
- **Off-site Backup:** Selalu pindahkan file `.tar.gz` dari folder `backups/` ke server lain, cloud storage (S3/GCS), atau drive eksternal secara berkala.
- **Automation:** Anda dapat menambahkan script backup ke `crontab` untuk melakukan backup otomatis setiap malam.
  ```bash
  # Contoh cronjob pada jam 2 pagi (jalankan sebagai root)
  0 2 * * * /home/mamat/rancher/management/rancher-backup.sh
  ```
- **Verifikasi:** Lakukan uji coba restore secara berkala di lingkungan testing untuk memastikan file backup tidak korup dan dapat digunakan saat diperlukan.

## Kontak & Troubleshooting
Jika terjadi masalah saat restore seperti error "reset-flag", silakan merujuk ke bagian **Troubleshooting** di file `README.md` utama.
