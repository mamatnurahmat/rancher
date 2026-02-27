# Panduan Eksposur Service Kubernetes via Caddy Reverse Proxy

Dokumen ini menjelaskan alur kerja untuk mendeploy aplikasi di Kubernetes (Rancher) menggunakan **Service NodePort** dan mengeksposnya ke publik menggunakan **Caddy Server** sebagai Reverse Proxy dengan asumsi penggunaan DNS publik/asli.

---

## 1. Konsep Arsitektur (Real Server Scenario)

Dalam skenario server produksi, alurnya adalah sebagai berikut:

`User` -> `DNS (app.domain.com)` -> `Caddy Server (Port 80/443)` -> `Worker Node (IP:NodePort)`

### Komponen Utama:
- **Aplikasi**: Berjalan di dalam pod Kubernetes.
- **Service (NodePort)**: Membuka port statis (30000-32767) pada setiap node worker Kubernetes.
- **Caddy**: Berfungsi sebagai pintu gerbang utama yang menangani SSL (HTTPS) dan meneruskan traffic ke IP salah satu Worker Node pada port NodePort tersebut.

---

## 2. Langkah-langkah Implementasi

### A. Deploy Aplikasi & Service (Kubernetes Side)
Buat manifest YAML atau deploy via Dashboard Rancher. Pastikan tipe Service adalah `NodePort`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: my-app-service
spec:
  type: NodePort
  selector:
    app: my-app
  ports:
    - port: 80          # Port internal cluster
      targetPort: 80    # Port di dalam container
      nodePort: 30605   # Port yang bisa diakses dari IP Node/Host
```

### B. Konfigurasi DNS (Public DNS Side)
Di panel kontrol domain Anda (Cloudflare, GoDaddy, dsb), buat entri:
- **Type**: `A`
- **Name**: `app.example.com`
- **Content**: `IP_PUBLIC_SERVER_CADDY`

### C. Konfigurasi Caddy (Reverse Proxy Side)
Edit `Caddyfile` untuk mengarahkan domain asli ke IP internal cluster dan NodePort yang sesuai.

```caddyfile
# Contoh menggunakan Domain Publik
app.example.com {
    # Terapkan SSL Secara Otomatis (Caddy handle Let's Encrypt)
    # Target adalah IP Worker Node dan NodePort service
    reverse_proxy 172.18.0.2:30605 
    
    encode gzip
    header {
        # Security Headers (Optional but Recommended)
        Strict-Transport-Security "max-age=31536000;"
        X-Content-Type-Options nosniff
        X-Frame-Options DENY
    }
}
```

---

## 3. Mengapa Menggunakan Metode Ini? (Best Practices)

1.  **SSL Management**: Anda tidak perlu mengurus sertifikat SSL di dalam setiap aplikasi. Caddy akan mengurus sertifikat Let's Encrypt secara otomatis selama DNS sudah mengarah ke IP Server Caddy.
2.  **Keamanan**: Worker Node Kubernetes tidak perlu dibuka port 80/443-nya ke publik. Cukup port Caddy yang dibuka, dan Caddy berkomunikasi secara internal ke NodePort.
3.  **Abstraksi**: Pengguna tidak perlu tahu aplikasi Anda berjalan di port `30605`. Mereka hanya mengakses melalui domain standar `https://app.example.com`.

---

## 4. Tips Troubleshooting (Real Server)

- **Firewall**: Pastikan port NodePort (misal: 30605) diizinkan di firewall server jika Caddy dan Kubernetes berada di host yang berbeda.
- **Health Check**: Jika Worker Node Kubernetes berubah IP-nya, pastikan konfigurasi `reverse_proxy` di Caddy diperbarui.
- **Load Balancing**: Jika Anda memiliki banyak Worker Node, Anda bisa mengarahkan Caddy ke Load Balancer internal atau menggunakan fitur load balancing bawaan Caddy:
  ```caddyfile
  reverse_proxy 192.168.1.10:30605 192.168.1.11:30605 {
      lb_policy round_robin
  }
  ```
