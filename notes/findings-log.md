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
| 2026-12-03T19:13:06Z | Claude (for bahal) | Docker Desktop failed to start: secrets-engine could not rename stale engine.sock (AF_UNIX socket left from 2026-11-30) | Moved %LOCALAPPDATA%\docker-secrets-engine aside (renamed, not deleted); Docker started; did NOT use "Reset to factory defaults" |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Restarted crAPI; scripts/check-exposure.ps1 | PASS again (loopback-only) |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Installed Burp Suite Community 2026.3.3 and upgraded Postman to 12.39.5 via winget (hashes verified) | Tooling ready; GUI first-run is user's step |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Created lab users A and B (usera/userb@finshield.test); credentials only in git-ignored .env | Two identities for authz testing |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Baseline traffic: 14 authenticated calls 200; unauthenticated dashboard 404, workshop 401, community 401 | Inconsistent auth errors noted (candidate C8) |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Vehicle onboarding via emailed VIN+pincode for A and B; location endpoint returns email/fullName | Data flow mapped |
| 2026-12-03T19:13:06Z | Claude (for bahal) | JWT: RS256, no kid, 168 h lifetime, role claim in token | Candidate C8 |
| 2026-12-03T19:13:06Z | Claude (for bahal) | Spec inventory: 44 operations, 10 unauthenticated by design; 9 Phase 2 candidates (C1-C9) | docs/attack-surface.md |
| 2026-12-03T20:22:40Z | Claude (for bahal) | Phase 2 tested candidates C1-C9 with lab users A/B; reproducible harness scripts/phase2_tests.py | 8 findings confirmed, 1 negative control, 1 inconclusive |
| 2026-12-03T20:22:40Z | Claude (for bahal) | F1 BOLA vehicle location, F2 BOLA orders, F3 BFLA users/all, F4 BFLA admin video delete, F5 negative-qty credit mint, F6 pincode exposure, F7 SSRF contact_mechanic, F8 misconfig | docs/findings/phase2-findings.md |
| 2026-12-03T20:22:40Z | Claude (for bahal) | C4a signup role/credit mass assignment = NOT vulnerable (fields ignored); C2 OTP throttling = inconclusive (500s, no lockout seen) | Recorded honestly, not claimed as findings |
| 2026-12-03T20:22:40Z | Claude (for bahal) | Lab state mutated by tests (A credit raised via F5, seed video deleted via F4, test orders/users created) | Expected; reset with 'docker compose down -v && up' if a clean slate is needed |
| 2026-12-03T21:14:43Z | Claude (for bahal) | Phase 3: deployed Wazuh manager 4.9.2 (manager-only, ~270 MiB) for the 16 GB lab; indexer/dashboard documented but not run | scripts/wazuh-up.ps1 |
| 2026-12-03T21:14:43Z | Claude (for bahal) | Ingestion: crapi-web nginx access log -> ship-logs.ps1 -> manager localfile -> web-accesslog decoder. Windows bind-mount for the log file failed (file lock/inotify); switched to the container's own FS | Non-invasive; crAPI unchanged |
| 2026-12-03T21:14:43Z | Claude (for bahal) | Tuning: rules must use <if_group>accesslog</if_group> (built-in 31108 swallowed <if_sid>31100</if_sid>); confirmed decoder fields url/id/protocol/srcip via wazuh-logtest | wazuh/rules/local_rules.xml |
| 2026-12-03T21:14:43Z | Claude (for bahal) | 8 detection rules fired on replayed attacks (F1,F2,F3,F4,F7,C2,401-burst,404-burst) - real alerts in alerts.json | evidence/phase3-detections-evidence.md |
| 2026-12-03T21:14:43Z | Claude (for bahal) | Tuning: base rules -> level 2 so only bursts alert; controlled test cut individual-401 alerts 18 -> 0, burst still fired | docs/findings/phase3-detections.md |
| 2026-12-03T21:14:43Z | Claude (for bahal) | Gaps recorded: F5 (body not in access log), F7 target URL (body), F1/F2 cross-user identity (no user id in log), F6 (needs response inspection); srcip is Docker gateway only | Honest limitations |
| 2026-12-05T08:44:18Z | Claude (for bahal) | Phase 4: built FinShield hardening gateway (OpenResty) on 127.0.0.1:8880 in front of crAPI; scripts/gateway-up.ps1 | Compensating controls without changing crAPI |
| 2026-12-05T08:44:18Z | Claude (for bahal) | Gateway controls: deny management/admin (F3/F4), reject negative order qty (F5), allow-list contact_mechanic host (F7), rate-limit auth/OTP (C2), security headers, JSON audit logging | gateway/nginx.conf |
| 2026-12-05T08:44:18Z | Claude (for bahal) | Before/after (scripts/phase4_retest.py): F3 200->403, F4 200->403, F5 200->400, F7 200->400, C2 0/8->4/8 429; F1 200->200 (NOT fixable at proxy) | evidence/phase4-before-after.md |
| 2026-12-05T08:44:18Z | Claude (for bahal) | Gateway decision logs shipped to Wazuh; rule 100161 alerts on blocked:* (bfla-management/admin, ssrf) - closes Phase 3 body-visibility gap | wazuh/rules/local_rules.xml |
| 2026-12-05T08:44:18Z | Claude (for bahal) | True code-level fixes (F1/F2 ownership, F3/F4 role checks, F6 DTO, F8 JWT) recorded as recommendations, NOT implemented/tested | docs/findings/phase4-hardening.md |
| 2026-12-05T08:51:16Z | Claude (for bahal) | Phase 5: verified OWASP API Top 10 2023 (API1/2/6/7 numbers), PCI DSS v4.0.1 structure, RBI Master Direction RBI/2020-21/74 via web search | Standards grounded, not from memory |
| 2026-12-05T08:51:16Z | Claude (for bahal) | Wrote docs/risk-register.md (likelihood x impact matrix, proposed CVSS vectors TBC), docs/compliance-mapping.md (clause numbers marked TBC), docs/executive-summary.md (with limitations) | Govern layer complete |
| 2026-12-05T08:51:16Z | Claude (for bahal) | README updated: all 5 phases done, document index, hardened-path note, consolidated limitations | Project complete |
