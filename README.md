# FinShield

FinShield is an attack-detect-defend-govern project built on [OWASP crAPI](https://github.com/OWASP/crAPI), a deliberately vulnerable fintech-style API. It works through the full defender's loop: understand, test, detect, fix and document.

## Scope and safety
- The lab is local and isolated. The only target is crAPI running on this machine, bound to `127.0.0.1`.
- Testing follows crAPI's own documented challenges and the OWASP API Security Top 10.
- crAPI is a training app, not a real bank. Its findings come from documented challenges, so they are not novel discoveries.

## Status
| Phase | Topic | Status |
|---|---|---|
| 0 | Environment setup | done: crAPI running, loopback-only verified |
| 1 | Recon and tooling | done: 44-op inventory, roles, data flows, 9 candidates |
| 2 | Testing documented weaknesses | done: 8 findings confirmed with evidence |
| 3 | Detection engineering (Wazuh) | done: 8 rules firing, tuned, gaps documented |
| 4 | Defence and hardening | done: gateway controls, before/after proven |
| 5 | Risk and compliance write-up | done: risk register, standards mapping, exec summary |

## Start here (key documents)
- **[Executive summary](docs/executive-summary.md)** — one page, with limitations.
- [Risk register](docs/risk-register.md) · [Compliance mapping](docs/compliance-mapping.md)
- Findings: [Phase 2 (vulns)](docs/findings/phase2-findings.md) · [Phase 3 (detections)](docs/findings/phase3-detections.md) · [Phase 4 (hardening)](docs/findings/phase4-hardening.md)
- [Attack surface](docs/attack-surface.md) · [Architecture](docs/architecture.md)

## Layout
- `docs/`: architecture, attack surface, findings, risk register, compliance, exec summary
- `gateway/`: Phase 4 hardening reverse-proxy (OpenResty) config
- `wazuh/`: Phase 3 detection rules and manager config
- `postman/`: generated collection and environment template (no secrets)
- `scripts/`: exposure check, recon, Postman builder, Wazuh/gateway setup, attack replay, before/after re-test
- `notes/`: running findings log and lab notes
- `evidence/`: curated request/response evidence (raw captures are git-ignored)
- `.env.example`: configuration keys. Copy it to `.env`, which is never committed.

## Conventions
- Timestamps are UTC ISO 8601 (`2026-11-30T10:15:00Z`).
- Audit and log entries use the shape `who, what, when, decision` (shared with SentinelPay and RingGuard).

## Running the lab
```powershell
docker compose -f crAPI/deploy/docker/docker-compose.yml --project-directory crAPI/deploy/docker up -d --wait
powershell -File scripts/check-exposure.ps1   # must print RESULT: PASS
```
- Web UI: http://127.0.0.1:8888
- MailHog (signup/OTP emails): http://127.0.0.1:8025
- Stop: `docker compose -f crAPI/deploy/docker/docker-compose.yml --project-directory crAPI/deploy/docker down`

Clone crAPI first with `git clone https://github.com/OWASP/crAPI.git crAPI`. The clone is git-ignored, and the image versions used are recorded in `docs/image-digests.md`.

## Hardened path (Phase 4)
Start the gateway with `scripts/gateway-up.ps1`; the hardened entry is http://127.0.0.1:8880 (crAPI direct stays on :8888 for before/after comparison).

## Limitations
See the [executive summary](docs/executive-summary.md#limitations-read-before-citing-any-result) for the full list. In short: crAPI is a training app (findings are documented challenges, not novel); code-level fixes are recommendations, not implemented; standards clause numbers are marked "to be confirmed"; Wazuh runs manager-only on 16 GB; the chatbot/LLM challenges need a paid key and are out of scope; `latest` image tags are pinned by digest in `docs/image-digests.md`.
