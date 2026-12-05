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
| 5 | Risk and compliance write-up | not started |

## Layout
- `docs/`: architecture, attack surface, tooling setup, reports
- `postman/`: generated collection and environment template (no secrets)
- `scripts/`: exposure check, baseline recon, Postman builder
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

## Limitations (Phase 0)
- crAPI's LLM chatbot challenges need a paid API key, so they are out of scope.
- Images use floating `latest` tags. Results are tied to the digests recorded on 2026-11-30.
