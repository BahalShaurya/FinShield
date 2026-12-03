# Phase 2 findings register

**Target:** OWASP crAPI, local lab (`127.0.0.1`), images per `docs/image-digests.md`.
**Method:** each flagged candidate (C1–C9 in `docs/attack-surface.md`) tested with two lab users (A, B). Reproduce with `python scripts/phase2_tests.py`; raw request/response evidence in `evidence/phase2-evidence.md`.
**Date:** 2026-12-04.

## How to read this
- **Status:** *Confirmed* = a real request proved it; *Not vulnerable* = tested and did not reproduce; *Inconclusive* = tested, result not yet clear.
- **Severity** is my qualitative assessment for a payments context (likelihood × impact), not a vendor rating. CVSS vectors are **proposed, to be confirmed** with the official FIRST calculator before Phase 5.
- **OWASP API category names** are from the OWASP API Security Top 10 (2023). The exact Axx numbering is **to be confirmed** against owasp.org before Phase 5, so only names are used here.
- crAPI is a deliberately vulnerable training app. These correspond to documented challenges; they are **not novel discoveries**.

## Summary
| ID | Finding | Status | Severity | OWASP API category (name) |
|---|---|---|---|---|
| F1 | Read any user's vehicle location by UUID | Confirmed | High | Broken Object Level Authorization |
| F2 | Read any user's order by enumerating order IDs | Confirmed | High | Broken Object Level Authorization |
| F3 | Any user lists all customers' email + credit | Confirmed | High | Broken Function Level Authorization / excessive data exposure |
| F4 | Normal user runs an admin delete (no role gate) | Confirmed | Medium | Broken Function Level Authorization |
| F5 | Negative order quantity mints store credit | Confirmed | High | Unrestricted access to sensitive business flows / input validation |
| F6 | Vehicle object returns pincode + previous owners | Confirmed | Medium | Broken Object Property Level Authorization (excessive data exposure) |
| F7 | SSRF via `contact_mechanic` `mechanic_api` field | Confirmed | High | Server-Side Request Forgery |
| F8 | Misconfig: 7-day JWT, inconsistent auth errors, framework detail leak | Confirmed | Low | Security Misconfiguration |
| C2 | No throttling seen on OTP check | Inconclusive | (High if confirmed) | Broken Authentication / Unrestricted Resource Consumption |
| C4a | Mass assignment of role/credit at signup | Not vulnerable | — | (control test) |

---

## F1 — Broken Object Level Authorization on vehicle location
- **What:** An authenticated user can read any other user's vehicle location (GPS latitude/longitude), full name and email by calling the location endpoint with another user's vehicle UUID. The server does not check that the vehicle belongs to the caller.
- **Where:** `GET /identity/api/v2/vehicle/{uuid}/location`.
- **How the ID is obtained:** `GET /community/api/v2/community/posts/recent` returns each author's `vehicleid`, so the UUID needed for this attack is handed to any logged-in user (see F3-style exposure).
- **Evidence:** `evidence/phase2-evidence.md` F1 — User A (`usera`) retrieved User B's record: `{"vehicleLocation":{"latitude":"37.746880","longitude":"-84.301460"},"fullName":"FinShield User B","email":"userb@finshield.test"}` with HTTP 200.
- **Business impact (payments):** In a fintech/connected-car product, this is live physical-location tracking of arbitrary customers plus PII — a privacy and physical-safety breach, and a reportable data-protection incident.
- **Severity: High.** Trivial to exploit by any registered user; discloses location + PII of every user; the required object IDs are themselves exposed. *Proposed CVSS 3.1 (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N.*

## F2 — Broken Object Level Authorization on orders
- **What:** An authenticated user can read any order by numeric ID; IDs are sequential and enumerable.
- **Where:** `GET /workshop/api/shop/orders/{order_id}`.
- **Evidence:** F2 — User A read User B's order #N (`"user":{"email":"userb@finshield.test","number":"9000000011"}`, product, quantity, `transaction_id`, status) with 200, and received 200 for order IDs 1–5.
- **Business impact (payments):** Discloses other customers' purchases, contact details and transaction identifiers. Sequential IDs make bulk harvesting straightforward; transaction IDs may enable follow-on fraud (refund/return abuse).
- **Severity: High.** Any user; sequential IDs; customer PII + transaction data. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N.*

## F3 — Broken Function Level Authorization: customer list exposed to any user
- **What:** A normal user can call a management endpoint that returns every user's email and credit balance.
- **Where:** `GET /workshop/api/management/users/all`.
- **Evidence:** F3 — User A (ROLE_USER) received `{"users":[{"user":{"email":"adam007@example.com",...},"available_credit":100.0}, ...]}` with 200.
- **Business impact (payments):** A full customer roster with balances is exactly the data used for targeted phishing and account-takeover triage. One authenticated request dumps the customer base.
- **Severity: High.** No special role required; discloses the whole user base and financial balances. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:H/I:N/A:N.*

## F4 — Broken Function Level Authorization: admin delete without a role gate
- **What:** An endpoint namespaced under `/admin/` runs for a normal user. Deleting an existing video returns 200 "deleted successfully"; a non-existent ID returns 404 — so the handler executes for a ROLE_USER caller, i.e. there is no role check in front of it. A proper gate would return 401/403 before reaching the handler.
- **Where:** `DELETE /identity/api/v2/admin/videos/{video_id}`.
- **Evidence:** F4 — User A got 200 "User video deleted successfully." for a real video ID and 404 for a bogus one; never 401/403.
- **Business impact (payments):** Demonstrates that admin-namespaced functions are not consistently role-gated. The data destroyed here (profile videos) is low-value, but the same missing-gate pattern on a higher-value admin action would be severe.
- **Severity: Medium.** Integrity impact is real but currently limited to profile videos; rated for its blast radius, flagged as a systemic design signal. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:L/A:L.*

## F5 — Negative order quantity mints store credit
- **What:** Submitting an order with a negative quantity is accepted and increases the user's credit balance (negative price × quantity credited back).
- **Where:** `POST /workshop/api/shop/orders` with `{"product_id":1,"quantity":-50}`.
- **Evidence:** F5 — credit moved from 100.0 to 600.0 after one request (a $10 item × −50); the order is stored with `"quantity":-50,"status":"delivered"`.
- **Business impact (payments):** Direct creation of monetary value out of nothing — the most serious class of flaw for a payments system. Repeatable to any balance.
- **Severity: High.** Trivial, authenticated, direct financial integrity impact. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:N/I:H/A:N.*

## F6 — Excessive data exposure on vehicle object
- **What:** The vehicle listing returns `pincode` and `previousOwners` to the user.
- **Where:** `GET /identity/api/v2/vehicle/vehicles` (fields: `id, model, owner, pincode, previousOwners, status, uuid, vehicleLocation, vin, year`).
- **Business impact (payments):** The pincode is the secret paired with the VIN to claim/pair a vehicle (see Phase 1 onboarding flow). Returning it in an API response, combined with F1/F3 ID exposure, lowers the bar for vehicle-takeover-style abuse. `previousOwners` is additional PII.
- **Severity: Medium.** Sensitive field over-exposure; enables other findings. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:U/C:L/I:N/A:N.*

## F7 — Server-Side Request Forgery via `contact_mechanic`
- **What:** The server performs an HTTP request to a URL supplied by the caller in `mechanic_api` and returns the response body. Pointing it at an internal-only service (not published to the host) returns that service's data.
- **Where:** `POST /workshop/api/merchant/contact_mechanic`, field `mechanic_api` (also `number_of_repeats` / `repeat_request_if_failed`, which enable request amplification).
- **Evidence:** F7 — `mechanic_api=http://mailhog:8025/api/v2/messages` (an internal Docker service) returned `{"response_from_mechanic_api":{...MailHog messages...}}` with 200. Tested with `number_of_repeats:1` to avoid amplification.
- **Business impact (payments):** SSRF can reach internal services, cloud metadata endpoints and admin interfaces behind the gateway, and the repeat feature can be used for amplification/DoS. A classic pivot into internal infrastructure.
- **Severity: High.** Reaches internal network from an authenticated request; amplification available. *Proposed CVSS (to be confirmed): AV:N/AC:L/PR:L/UI:N/S:C/C:H/I:L/A:L.*

## F8 — Security misconfiguration (grouped)
- **What:** (a) JWTs are valid for **168 hours (7 days)**; (b) unauthenticated requests return inconsistent statuses/messages per service — `/identity/.../dashboard` → 404 "Given Email is not registered!", workshop → 401 "JWT Token required!", community → 401 "Unauthorized"; (c) `v2.7/user/login-with-token` leaks a Spring class name (`org.springframework.validation.BeanPropertyBindingResult`) in a validation error.
- **Where:** token issuance (identity), error handling across services.
- **Business impact (payments):** Long-lived tokens widen the window for stolen-token reuse. Inconsistent auth errors enable user/endpoint enumeration. Framework detail leakage aids targeting.
- **Severity: Low** (individually minor; grouped for completeness and because they compound other findings).

---

## Inconclusive / negative results (recorded honestly)

### C2 — OTP throttling: inconclusive
Triggered `forget-password` (200), then sent 20 wrong OTPs each to `v3/check-otp` and `v2/check-otp` (40 total). No `429`, lockout, or CAPTCHA appeared — all requests were served, which points toward missing rate limiting. **However**, wrong OTPs returned HTTP 500 (terse `"ERROR.."`, no stack trace) rather than a clean "invalid OTP" response, so brute-forceability of the OTP itself is **not yet confirmed**. To confirm in tuning: drive the clean path with a known-good OTP from MailHog and measure whether many guesses are accepted without throttling. *Do not cite as a finding until confirmed.*

### C4a — Mass assignment of role/credit at signup: not vulnerable
Signed up with `role:ROLE_ADMIN` and `available_credit:999999` injected into the body. The resulting account was `ROLE_USER` with credit `100.0` — the extra fields were ignored. **Not vulnerable** on this path. (Other mass-assignment vectors, e.g. order/profile updates, remain to be tested in a later pass.)

## Not yet tested (carried forward)
- Mechanic reports BOLA (`GET /workshop/api/mechanic/mechanic_report`) and `receive_report` (unauthenticated).
- Coupon logic (`validate-coupon`, `apply_coupon`) for amount tampering / replay.
- `return_qr_code` (unauthenticated) and `return_order`.
- JWT algorithm/signature trust (e.g. alg confusion) — requires careful, non-destructive testing.
