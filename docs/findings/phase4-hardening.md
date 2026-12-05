# Phase 4 — Defence and hardening

**Goal:** fix the Phase 2 findings where practical, then re-test to prove before/after.
**Date:** 2026-12-05.
**Reproduce:** `scripts/gateway-up.ps1` (gateway), `scripts/phase4_retest.py` (before/after), `scripts/ship-logs.ps1` (gateway→Wazuh).
Evidence: `evidence/phase4-before-after.md`. Config: `gateway/nginx.conf`.

## Approach (and its honesty boundary)
crAPI's services are third-party images we do not rebuild, so fixes are applied as a **hardening reverse-proxy gateway** (OpenResty) in front of crAPI — a real, production-legitimate compensating-control pattern (a WAF/API gateway).

- A gateway control **mitigates** a finding at the perimeter. It is a real fix for things the perimeter can decide (rate limits, input shape, endpoint exposure).
- A gateway **cannot** decide per-object ownership (it has no application context), so true **BOLA/BOPLA fixes belong in crAPI's code**. Those are written up as recommendations below and are **explicitly not claimed as fixed**, because they were not implemented and re-tested.

```
tester ──► 127.0.0.1:8880  FinShield gateway (OpenResty)  ──► crapi-web:80 ──► crAPI services
                           rate limit · deny · validate · log        (unchanged)
crAPI still reachable directly on 127.0.0.1:8888 for before/after comparison.
```

## Controls implemented (gateway/nginx.conf)
| Control | Mechanism | Finding(s) addressed |
|---|---|---|
| Endpoint deny | `location` → 403 on `/management/users/all` and `/identity/api/v2/admin/` | F3, F4 |
| Input validation | OpenResty Lua: reject order `quantity` ≤ 0 / non-integer (400) | F5 |
| Anti-SSRF | Lua: allow `contact_mechanic` only to an allow-listed `mechanic_api` host (400 otherwise) | F7 |
| Rate limiting | `limit_req` auth zone 5 r/min (OTP/login/forget-password); general 120 r/min | C2; slows F2, 401/404 bursts |
| Security headers | `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `server_tokens off` | F8 (partial) |
| Security logging | structured JSON `who/what/when/decision`, shipped to Wazuh | closes Phase 3 logging gap |

## Before / after (measured, `scripts/phase4_retest.py`)
| Finding | Test | Direct :8888 | Gateway :8880 | Mitigated |
|---|---|---|---|---|
| F3 | GET management/users/all | 200 | **403** | yes ✅ |
| F4 | DELETE /admin/videos/4 | 200 | **403** | yes ✅ |
| F5 | POST orders quantity=-50 | 200 (credit minted) | **400** | yes ✅ |
| F7 | contact_mechanic → internal URL | 200 (SSRF) | **400** | yes ✅ |
| C2 | 8× OTP check (429 count) | 0/8 | **4/8** | yes ✅ |
| F1 | cross-user vehicle location | 200 | 200 | **no — needs code fix** |

F1 is the deliberate honest negative: the proxy returns 200 because it cannot know the caller does not own that vehicle. See the code fix below.

## Detection after hardening (ties back to Phase 3)
The gateway logs every decision; Wazuh rule **100161** alerts on `decision:"blocked:*"`. Confirmed firing for `blocked:bfla-management`, `blocked:bfla-admin`, and `blocked:ssrf-mechanic_api` (evidence in `wazuh/`). This is better than Phase 3's access-log view: the gateway sees the request **body**, so SSRF and negative-quantity blocks are now detectable — the gap F5/F7 had in Phase 3.

## True fixes that require crAPI code changes (recommendations — NOT implemented/tested)
Marked clearly as recommendations, per the honesty rule.
1. **F1/F2 BOLA — object ownership check.** In the vehicle-location and order handlers, after loading the object by ID, verify it belongs to the authenticated user (`object.owner_id == jwt.user_id`) and return 403/404 otherwise. This is the only correct fix; the gateway cannot do it.
2. **F3/F4 BFLA — server-side role checks.** Gate `/management/*` and `/admin/*` on `ROLE_ADMIN` in the service, not only at the proxy, so the control holds even if the proxy is bypassed (defence in depth).
3. **F6 excessive data exposure.** Return a DTO without `pincode`/`previousOwners`; never serialise internal fields.
4. **F8 misconfiguration.** Shorten JWT lifetime (e.g. ≤ 1 h + refresh), add a `kid`, and return uniform auth errors.
5. **F5 server-side validation.** Validate `quantity ≥ 1` in the order service too (the gateway check is a compensating layer, not a substitute).

## Reusable controls for SentinelPay and RingGuard
These are written to port directly to the other two APIs (per the merge-readiness note):
- **Authentication:** short-lived tokens, server-side role checks on every privileged route, uniform error responses.
- **Rate limiting:** strict on auth/OTP, general cap elsewhere (the `limit_req` zones here are a template).
- **Input validation:** reject out-of-range/!well-typed fields (quantity, amounts) at the edge *and* in the service.
- **Anti-SSRF:** allow-list outbound hosts for any server-side fetch; never fetch a caller-supplied URL unchecked.
- **Security logging:** emit `who/what/when/decision` JSON on every security-relevant decision and ship it to the SIEM (Wazuh) — the shared audit shape across all three projects.

## Limitations
- Gateway controls are compensating, not root-cause fixes; crAPI's code is still vulnerable if reached directly (shown: :8888 still exploitable). Defence in depth needs both.
- The allow-list/validation rules are lab-scoped examples, not a hardened WAF ruleset.
- F1/F6 code fixes are recommendations only and remain to be implemented and re-tested before any "fixed" claim.
