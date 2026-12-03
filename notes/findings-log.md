# FinShield running log

A running log of every lab action. Entry shape (shared with SentinelPay and RingGuard): **who, what, when (UTC ISO 8601), decision**.
Security findings start in Phase 2. Phase 0 entries record environment facts and decisions.

| when (UTC) | who | what | decision / result |
|---|---|---|---|
| 2026-11-30T04:14:37Z | Claude (for bahal) | Checked host: Lenovo 83JG, 16 GB RAM, 277 GB free on C:, firmware virtualization = True (VBS running) | No BIOS change needed |
| 2026-11-30T04:14:37Z | Claude (for bahal) | Checked WSL: WSL2 already installed, Ubuntu distro, kernel 6.18.58.1-microsoft-standard-WSL2 | Reuse it, no reinstall |
| 2026-11-30T04:14:37Z | Claude (for bahal) | Docker Desktop not present; installing 4.100.1 via winget (source desktop.docker.com) | Install with WSL2 backend |
| 2026-11-30T04:24:07Z | Claude (for bahal) | Docker Desktop running: engine 29.9.3, WSL2 backend, 16 CPUs, ~7.4 GiB visible to Docker | Ready for crAPI |
| 2026-11-30T04:24:07Z | Claude (for bahal) | Pre-start port baseline: nothing listening on 8888/30080/8443/30443/8025/5500 | Clean baseline for comparison |
| 2026-11-30T04:24:07Z | Claude (for bahal) | Pulled crAPI images (tags are `latest`); digests recorded in docs/image-digests.md | Pin by digest for reproducibility |
| 2026-11-30T04:28:00Z | Claude (for bahal) | `docker compose up -d --wait`: all 10 containers up; 9 pass their healthcheck, crapi-chatbot defines none (compose --wait counts it as ready because it is running) | crAPI running |
| 2026-11-30T04:28:00Z | Claude (for bahal) | scripts/check-exposure.ps1: 6 published ports, all 127.0.0.1; Windows listeners only on 127.0.0.1 | PASS, saved to evidence/phase0-exposure-check.txt |
| 2026-11-30T04:28:00Z | Claude (for bahal) | From Wi-Fi IP 192.168.0.113 and WSL vEthernet IP: ports 8888/8025/5500/8443 refused; from 127.0.0.1: 200 OK | Lab not reachable from network |
| 2026-11-30T04:28:00Z | Claude (for bahal) | Idle memory ~703 MiB total; crapi-chatbot and chromadb have no memory limit | Headroom OK for Wazuh; watch the unlimited ones |
| 2026-11-30T04:28:00Z | Claude (for bahal) | Noticed adapter 192.168.56.1 ("Ethernet 2"): a typical VirtualBox host-only address | To be confirmed with user; no conflict observed |
