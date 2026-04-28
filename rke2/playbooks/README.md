# RKE2 Cluster Infrastructure - Ansible Playbooks

Kumpulan Ansible playbook untuk provisioning dan manajemen RKE2 Kubernetes cluster dengan HAProxy sebagai load balancer.

---

## Diagram Infrastruktur

```mermaid
graph TB
    subgraph INTERNET["🌐 Internet / Client"]
        CLIENT[Client Request]
    end

    subgraph LB_ZONE["Load Balancer Zone"]
        HAPROXY["🔄 HAProxy VM\n193.6.3.2\nuser: mamat\n---\n:80 / :443 → HTTP/HTTPS Services\n:9345 → RKE2 API (TCP LB)\n:8404 → HAProxy Stats"]
    end

    subgraph RKE2_SERVER["RKE2 Control Plane"]
        SERVER01["☸️ rke2-server01\n193.6.2.4\nnode-kube001\n[PRIMARY etcd + API]"]
        SERVER02["☸️ rke2-server02\n193.6.2.10\nnode-kube002\n[JOIN etcd + API]"]
    end

    subgraph RKE2_FRONT["RKE2 Worker - Front (nodetype=front)"]
        FRONT01["🖥️ node-front001\n193.6.2.3"]
        FRONT02["🖥️ node-front002\n193.6.2.7"]
    end

    subgraph RKE2_BACK["RKE2 Worker - Back (nodetype=back)"]
        BACK01["🖥️ node-back001\n193.6.2.2"]
        BACK02["🖥️ node-back002\n193.6.2.6"]
    end

    CLIENT -->|HTTPS :443 / HTTP :80| HAPROXY
    HAPROXY -->|TCP :9345 primary| SERVER01
    HAPROXY -->|TCP :9345 backup| SERVER02

    SERVER01 <-->|etcd cluster sync| SERVER02

    FRONT01 -->|join cluster :9345| HAPROXY
    FRONT02 -->|join cluster :9345| HAPROXY
    BACK01  -->|join cluster :9345| HAPROXY
    BACK02  -->|join cluster :9345| HAPROXY

    HAPROXY -->|:8002–:8020 backend routing| FRONT01
    HAPROXY -->|:8002–:8020 backend routing| FRONT02
```

---

## Topologi Ringkas

| Role | Hostname | IP | Port |
|---|---|---|---|
| **HAProxy LB** | haproxy | `193.6.3.2` | 80, 443, 8404, **9345** |
| **RKE2 Server01** | node-kube001 | `193.6.2.4` | 9345, 6443 |
| **RKE2 Server02** | node-kube002 | `193.6.2.10` | 9345, 6443 |
| **Agent Front01** | node-front001 | `193.6.2.3` | 8002–8020 |
| **Agent Front02** | node-front002 | `193.6.2.7` | 8002–8020 |
| **Agent Back01** | node-back001 | `193.6.2.2` | — |
| **Agent Back02** | node-back002 | `193.6.2.6` | — |

---

## Struktur Playbook

```
playbooks/
├── 00-1-update-haproxy-config.yml   → Update HAProxy config (backup + validate + auto-rollback)
├── 00-rollback-haproxy-config.yml   → Manual rollback HAProxy config
├── 01-setup-rke2-server01.yml       → Install RKE2 Server01 (Primary, 193.6.2.4)
├── 02-setup-rke2-agent-front01.yml  → Install RKE2 Agent Front01 (193.6.2.3)
├── 03-setup-rke2-agent-back01.yml   → Install RKE2 Agent Back01 (193.6.2.2)
├── 04-setup-rke2-agent-front02.yml  → Install RKE2 Agent Front02 (193.6.2.7)
├── 05-setup-rke2-agent-back02.yml   → Install RKE2 Agent Back02 (193.6.2.6)
└── 06-setup-rke2-server02.yml       → Install RKE2 Server02 Join Cluster (193.6.2.10)
```

---

## Urutan Pengerjaan

```mermaid
flowchart LR
    S0["00-1\nUpdate HAProxy\n+ RKE2 LB :9345"]
    S1["01\nSetup\nServer01"]
    S2["06\nSetup\nServer02\n(join)"]
    S3["02\nAgent\nFront01"]
    S4["04\nAgent\nFront02"]
    S5["03\nAgent\nBack01"]
    S6["05\nAgent\nBack02"]

    S0 --> S1 --> S2 --> S3 & S4 & S5 & S6
```

> **Step 00** (HAProxy) harus dikerjakan **pertama** agar port `:9345` sudah siap sebelum agent join.
> **Step 06** (Server02) harus dikerjakan **setelah Server01** running agar bisa join etcd cluster.

---

## Cara Menjalankan

```bash
# 1. Update HAProxy (tambah LB RKE2 port 9345)
ansible-playbook playbooks/00-1-update-haproxy-config.yml --ask-become-pass

# 2. Setup RKE2 Server01 (primary)
ansible-playbook playbooks/01-setup-rke2-server01.yml --ask-become-pass

# 3. Setup RKE2 Server02 (join cluster)
ansible-playbook playbooks/06-setup-rke2-server02.yml --ask-become-pass

# 4. Setup semua agent (bisa paralel setelah server ready)
ansible-playbook playbooks/02-setup-rke2-agent-front01.yml --ask-become-pass
ansible-playbook playbooks/03-setup-rke2-agent-back01.yml  --ask-become-pass
ansible-playbook playbooks/04-setup-rke2-agent-front02.yml --ask-become-pass
ansible-playbook playbooks/05-setup-rke2-agent-back02.yml  --ask-become-pass
```

---

## Switch Endpoint Agent (Langsung vs via HAProxy LB)

Setiap agent playbook memiliki dua opsi endpoint di bagian `vars`:

```yaml
vars:
  # Endpoint aktif - langsung ke rke2-server01
  rke2_server_url: "https://193.6.2.4:9345"
  # Endpoint via HAProxy balancer (uncomment untuk aktifkan)
  # rke2_server_url: "https://193.6.3.2:9345"
```

Cukup uncomment baris `rke2_server_url` yang diinginkan, lalu jalankan ulang playbook agent tersebut.

---

## HAProxy RKE2 Load Balancer Detail

```
frontend rke2-api  (TCP :9345)
        │
        ▼
backend rke2-server-backend
  ├── rke2-server01  193.6.2.4:9345   [PRIMARY]
  └── rke2-server02  193.6.2.10:9345  [BACKUP - failover]
```

- **Mode:** TCP (bukan HTTP) karena RKE2 menggunakan protokol binary
- **Balance:** `roundrobin` dengan `backup` flag pada server02 (failover, bukan aktif-aktif)
- **Health check:** `option tcp-check`

---

## Rollback HAProxy

```bash
# Rollback ke backup terbaru
ansible-playbook playbooks/00-rollback-haproxy-config.yml \
  -e "rollback_latest=true" --ask-become-pass

# Rollback ke backup spesifik
ansible-playbook playbooks/00-rollback-haproxy-config.yml \
  -e "rollback_target=haproxy-2.8.4.conf.bak-20260428T100000" \
  --ask-become-pass
```
