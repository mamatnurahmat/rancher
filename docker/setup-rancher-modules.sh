#!/bin/bash

# Pastikan script dijalankan sebagai root
if [ "$EUID" -ne 0 ]; then 
  echo "Error: Script ini harus dijalankan dengan root (gunakan sudo)."
  exit 1
fi

echo "--- Memuat Modul Kernel untuk Rancher/K3s ---"

# Daftar modul yang diperlukan
MODULES=("br_netfilter" "iptable_nat" "iptable_filter" "overlay")

for MODULE in "${MODULES[@]}"; do
  if modprobe "$MODULE"; then
    echo "[OK] Berhasil memuat modul: $MODULE"
  else
    echo "[ERROR] Gagal memuat modul: $MODULE"
  fi
done

echo "--- Mengatur Persistensi Modul (agar tetap aktif setelah reboot) ---"
printf "%s\n" "${MODULES[@]}" | tee /etc/modules-load.d/rancher.conf > /dev/null

echo "--- Mengatur Parameter Sysctl untuk Networking Kubernetes ---"
cat <<EOF | tee /etc/sysctl.d/99-rancher.conf > /dev/null
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF

# Terapkan perubahan sysctl secara langsung
sysctl --system

echo ""
echo "--- Selesai ---"
echo "Kebutuhan kernel untuk Rancher telah siap."
echo "Catatan: Jika Rancher sebelumnya gagal karena 'reset-flag', silakan hapus file tersebut di volume data Rancher."
