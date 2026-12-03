# Phase 3 — Detection engineering (Wazuh)

**Goal:** detect the Phase 2 findings from crAPI's logs, and record true positives, false positives and gaps honestly.
**Date:** 2026-12-04. **Wazuh:** `wazuh/wazuh-manager:4.9.2` (digest `sha256:b906ebfc…aa826`).
**Reproduce:** `scripts/wazuh-up.ps1`, then `scripts/ship-logs.ps1` (separate terminal), then `scripts/phase3_attacks.py`.
Rules: `wazuh/rules/local_rules.xml`. Evidence: `evidence/phase3-detections-evidence.md`.

## Deployment shape and why
Wazuh's full stack is manager + indexer (OpenSearch) + dashboard. On this 16 GB laptop, Docker's WSL2 VM sees ~7.4 GB and the indexer alone wants ~2 GB of JVM heap, so the full stack (~4 GB) would push the host hard into swap.

**Decision: run the Wazuh manager only.** The manager does the detection work — decoders, rules, alerting to `alerts.json`. Measured footprint: **~270 MiB** (crAPI + Wazuh together ~1.2 GiB). The indexer + dashboard (the heavy, ~2–4 GB part) are **documented but not run**; they add searchable storage and a web UI, not detection capability. Evidence here is the manager's real `alerts.json`, not dashboard screenshots.

## Ingestion pipeline
```
crapi-web (nginx, combined access log on stdout)
        │  scripts/ship-logs.ps1  (docker logs -f  →  docker exec tee)
        ▼
finshield-wazuh:/var/ossec/logs/crapi-web-access.log   (localfile, log_format apache)
        ▼
wazuh-logcollector → wazuh-analysisd → built-in web-accesslog decoder → FinShield rules → alerts.json
```
Non-invasive: crAPI is unchanged; we only read its stdout. The log is written to the manager's own filesystem (a Windows bind mount was tried first but file-locking/inotify across Docker Desktop was unreliable — recorded in the running log).

**Decoded fields available** (confirmed with `wazuh-logtest`): `url` (path), `id` (HTTP status), `protocol` (method), `srcip`. The access log has **no token or user identity** — this shapes what is detectable (below).

## Rules and results
All rules extend the built-in web parent via `<if_group>accesslog</if_group>` (basing on `<if_sid>31100</if_sid>` was swallowed by built-in rule 31108 — recorded during tuning). Each rule below fired on the replayed attack; see the evidence file for the alert JSON.

| Rule | Detects (finding) | Type | Level | Result |
|---|---|---|---|---|
| 100110 | F3 customer-list endpoint `GET /management/users/all` | signature | 10 | TP ✓ |
| 100111 | F4 admin endpoint `/identity/api/v2/admin/` | signature | 12 | TP ✓ |
| 100112 | F7 SSRF sink `contact_mechanic` | signature | 10 | TP ✓ |
| 100113 | F1 vehicle-location object access | signature | 8 | TP ✓ |
| 100120→100121 | F2 order-ID enumeration (8+/20s, one source) | frequency | 12 | TP ✓ |
| 100130→100131 | C2 OTP brute (10+ check-otp/30s, one source) | frequency | 12 | TP ✓ |
| 100140→100141 | 401 burst / token spray (15+/30s) | frequency | 10 | TP ✓ |
| 100150→100151 | 404 burst / endpoint scanning (20+/30s) | frequency | 8 | TP ✓ |

## Tuning performed
- **Base rules set to level 2** (`100120/100130/100140/100150`) so a single order fetch, OTP attempt, 401 or 404 does **not** alert — only the bursts do. Measured on a controlled 18-request 401 burst: individual-401 alerts went from **18 → 0**, while the burst alert still fired (**1**). Noise down, true positive kept.
- **`<if_group>accesslog</if_group>` instead of `<if_sid>31100</if_sid>`** after `wazuh-logtest` showed built-in rule 31108 ("ignored URLs") was winning and hiding the custom rules.

## False positives (honest)
- **100110 / 100111 / 100112 / 100113 fire on legitimate use too.** The access log can't tell an attacker from an authorised admin/owner, so these flag "a sensitive endpoint was used", not "it was abused". In a real deployment, `/management/users/all` and `/admin/*` should be admin-only, so any hit from a user context is worth an alert — but the log alone can't confirm the caller's role. **False-positive risk: an admin doing their job trips 100110/100111.**
- **Frequency rules can trip on heavy legitimate use** (e.g. a real user paging through many orders) — mitigated by thresholds, not eliminated.
- **`same_source_ip` is coarse here:** all traffic arrives from Docker's gateway IP (`172.18.0.1`), so per-client correlation collapses to one source. Real deployments need the client IP via `X-Forwarded-For` in the log format and decoder.

## Detection gaps (honest)
These Phase 2 findings are **not** detectable from the nginx access log, and are recorded as gaps:
- **F5 (negative-quantity credit mint):** the quantity is in the request **body**, which the access log does not contain. Needs app-level logging of order quantity/amount, or a WAF/body-inspection layer.
- **F7 target URL:** we detect that `contact_mechanic` was called, but the attacker-controlled `mechanic_api` URL is in the body — the specific SSRF target is invisible to this source.
- **F1 / F2 true cross-user abuse:** we detect access to / enumeration of sensitive objects, but the log has no caller identity or object owner, so we cannot prove a request was *cross-user*. Confirming real BOLA needs application logs correlating `user_id` with the object's owner.
- **F6 (excessive data exposure):** a normal `GET` returning too many fields is not an attack *event*; detecting it needs response-body inspection, not access logs.
- **F8 (misconfiguration):** a configuration state, not a runtime event — belongs to config review / hardening (Phase 4), not alerting.

## What this proves / limits
- Proves: a working Wazuh detection pipeline, custom rules mapped to real findings, each firing on real replayed traffic, with tuning that measurably cuts noise.
- Limits: access-log-only visibility (no bodies, no identity), single-source IP in this lab, and no indexer/dashboard. Closing the gaps above would need application-level security logging — which is exactly a Phase 4 hardening recommendation, reusable for SentinelPay and RingGuard.
