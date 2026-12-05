# FinShield risk register

**Scope:** findings from the crAPI lab (Phase 2), with the Phase 4 compensating controls and the code-level remediations still outstanding.
**Date:** 2026-12-05. **Owner:** (lab) — assign a real owner per finding in a production setting.

## Method (stated so ratings are reproducible, not plucked)
- **Likelihood** and **Impact** are rated High / Medium / Low for a *payments* context.
- **Risk = Likelihood × Impact** via this matrix:

| | Impact Low | Impact Med | Impact High |
|---|---|---|---|
| **Likelihood High** | Medium | High | High |
| **Likelihood Med** | Low | Medium | High |
| **Likelihood Low** | Low | Low | Medium |

- **CVSS vectors are proposed assessments, to be confirmed** with the official FIRST v3.1 calculator; numeric scores are intentionally not asserted here.
- **Status** separates the *code* state (crAPI unchanged = still vulnerable directly on :8888) from the *gateway* compensating control (Phase 4, on :8880).

## Register
| ID | Finding | OWASP API (2023)† | Data / asset at risk | Likelihood | Impact | Risk | Gateway control (:8880) | Code remediation (outstanding) |
|---|---|---|---|---|---|---|---|---|
| F1 | BOLA — read any vehicle's location | API1 Broken Object Level Authorization | Customer GPS location + name/email | High | High | **High** | ❌ not mitigable at proxy | Ownership check in handler |
| F2 | BOLA — read any order by ID | API1 Broken Object Level Authorization | Customer PII + transaction IDs | High | High | **High** | ⚠️ partial (rate limit) | Ownership check in handler |
| F3 | BFLA — any user lists all customers | API5 Broken Function Level Authorization‡ | Whole customer base + balances | High | High | **High** | ✅ denied (403) | Server-side `ROLE_ADMIN` gate |
| F4 | BFLA — admin delete without role gate | API5 Broken Function Level Authorization‡ | Admin function integrity | High | Medium | **High** | ✅ denied (403) | Server-side `ROLE_ADMIN` gate |
| F5 | Negative-quantity order mints credit | API6 Unrestricted Access to Sensitive Business Flows | Money / account balance | High | High | **High** | ✅ rejected (400) | Server-side `quantity ≥ 1` validation |
| F6 | Excessive data exposure (pincode) | API3 Broken Object Property Level Authorization‡ | Vehicle pincode, previous owners | Medium | Medium | **Medium** | ❌ response body not filtered | Return a DTO without secret fields |
| F7 | SSRF via `contact_mechanic` | API7 Server-Side Request Forgery | Internal services / cloud metadata | High | High | **High** | ✅ host allow-listed (400) | Server-side outbound allow-list |
| F8 | Misconfig (7-day JWT, inconsistent errors) | API8 Security Misconfiguration‡ | Session / enumeration surface | Low | Medium | **Low** | ⚠️ partial (headers only) | Short JWT + uniform errors |
| C2 | OTP throttling (unconfirmed) | API2 Broken Authentication / API4 Unrestricted Resource Consumption‡ | Account takeover via reset | **to be confirmed** | High | **TBC** | ✅ rate-limited (429) | Server-side attempt lockout |

† OWASP numbers **API1, API2, API6, API7 are verified** (search, 2026-12-05); **API3, API4, API5, API8 numbers are to be confirmed** against owasp.org/www-project-api-security (names are correct).
‡ number to be confirmed.

## Proposed CVSS 3.1 vectors (to be confirmed with the FIRST calculator)
| ID | Proposed vector | Band |
|---|---|---|
| F1 | AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N | High |
| F2 | AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N | High |
| F3 | AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N | High |
| F4 | AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:L/A:L | Medium |
| F5 | AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:H/A:N | High |
| F6 | AV:N/AC:L/PR:L/UI:N/S:U/C:L/I:N/A:N | Low–Medium |
| F7 | AV:N/AC:L/PR:L/UI:N/S:C/C:H/I:L/A:L | High |
| F8 | AV:N/AC:H/PR:N/UI:N/S:U/C:L/I:N/A:N | Low |

## Remediation priority (my recommendation)
1. **F5** (money minted) and **F3** (customer-base dump) — highest business impact; F3 is already contained by the gateway, F5 too, but both need the server-side fix.
2. **F1 / F2** (BOLA) — only code fixes close these; the gateway cannot.
3. **F7** (SSRF) — gateway-contained; add server-side allow-list for defence in depth.
4. **F4, F6, F8, C2** — important but lower blast radius; C2 needs confirmation first.

## Honesty notes
- crAPI is a deliberately vulnerable training app; these map to documented challenges and are **not novel discoveries**.
- "Gateway control" entries are **compensating controls**, verified by before/after test (`evidence/phase4-before-after.md`). They do not fix crAPI's code: direct access on :8888 is still vulnerable.
- No finding is marked "fixed": code remediations are recommendations not yet implemented or re-tested.
