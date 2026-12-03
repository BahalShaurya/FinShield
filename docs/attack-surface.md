# crAPI attack surface (Phase 1 recon)

**Sources:** crAPI's OpenAPI spec (`openapi-spec/crapi-openapi-spec.json`, 44 operations), service source code, and baseline traffic recorded with two lab users on 2026-12-04 (`evidence/phase1-baseline-traffic.md`).
**Status of claims:** "Observed" means seen in our own traffic. "Spec" means stated by crAPI's spec and not yet exercised. Every "candidate" is a hypothesis for Phase 2, **not** a finding.

## 1. Entry points
| Entry point | Bound to | Reaches |
|---|---|---|
| `http://127.0.0.1:8888` / `:30080` | loopback (verified Phase 0) | nginx in `crapi-web`, which routes `/identity`, `/community`, `/workshop`, `/chatbot`, `/mailhog`, `/.well-known/jwks.json` |
| `https://127.0.0.1:8443` / `:30443` | loopback | same as above over TLS |
| `http://127.0.0.1:8025` | loopback | MailHog UI/API: every email crAPI sends, readable without login (lab design) |
| `127.0.0.1:5500` | loopback | chatbot MCP server (out of scope: needs a paid LLM key) |

## 2. Endpoint inventory (spec, 44 operations)
| Area | Ops | Without a token (per spec) |
|---|---|---|
| Identity / Auth | 7 | all 7: signup, login, forget-password, **v2 and v3** check-otp, **v2.7 and v4.0** login-with-token |
| Identity / User | 10 | none |
| Identity / Admin | 1 | none (`DELETE /identity/api/v2/admin/videos/{video_id}`) |
| Identity / Vehicle | 4 | none |
| Community / Posts | 4 | none |
| Community / Coupon | 2 | none |
| Workshop / Shop | 10 | `GET /workshop/api/shop/return_qr_code` |
| Workshop / Mechanic | 6 | `GET /workshop/api/mechanic/receive_report`, `POST /workshop/api/mechanic/signup` |

**10 of 44 operations take no token by design.** These are the first things to watch in Phase 3 detections.

## 3. Roles and identities
| Role | Where seen | Notes |
|---|---|---|
| `ROLE_USER` | Observed: our users' dashboard returns `"role":"ROLE_USER"`; JWT claim `"role":"user"` | default for signup |
| `ROLE_MECHANIC` | Spec enum; mechanic endpoints | separate signup endpoint with no auth |
| `ROLE_ADMIN` | Spec enum; upstream seed data | seed admin with a documented default password (training app) |
| `ROLE_PREDEFINE` | upstream seed data (Adam, Pogba, Robot) | pre-loaded "victim" users |
| `ROLE_UNDEFINED` | Spec enum | purpose to be confirmed |

## 4. Authentication (observed)
- Login returns a **JWT signed with RS256**. The public key is published at `/.well-known/jwks.json`. That's normal for RS256, but the header carries no `kid`.
- **Token lifetime is 168 hours (7 days)** (`exp - iat`). That's long for a payments-style session.
- The token carries the role as a claim. Whether servers trust the claim or look up the role is **to be tested**.
- **Inconsistent unauthenticated responses:** `/identity/.../dashboard` without a token returns **404 "Given Email is not registered!"**, while workshop returns **401 "JWT Token required!"** and community returns **401 `{"error":"Unauthorized"}`**. Each service enforces auth its own way.

## 5. Key data flows (observed)
1. **Signup to vehicle onboarding:** signup leads to a welcome email (MailHog) containing **VIN + PIN code**. `POST /vehicle/add_vehicle` claims the car, and the car gets a **UUID**.
2. **Vehicle location:** `GET /identity/api/v2/vehicle/{uuid}/location` returns `carId`, `email`, `fullName` and `vehicleLocation`. Access is keyed by vehicle UUID.
3. **Community feed:** `GET /community/.../posts/recent` returns each author's **email and `vehicleid`** to any logged-in user (observed for the 3 seed users).
4. **Shop:** products list returns the user's `credit` (100.0 at signup); orders, returns and coupons modify it.
5. **Email as a side channel:** OTPs, VINs and PIN codes travel by email. In the lab anyone on the laptop can read them through MailHog.

## 6. Phase 2 candidates (hypotheses only)
OWASP API Security Top 10 (2023) category names are used. Category numbering is to be confirmed against owasp.org before Phase 5.

| # | Candidate | Why we suspect it | OWASP API category |
|---|---|---|---|
| C1 | Read another user's vehicle location | Flow 3 leaks other users' `vehicleid`, and flow 2 is keyed by that id | API1 Broken Object Level Authorization |
| C2 | Weak OTP brute force on password reset, especially the older `v2` check-otp | Two OTP endpoint versions exist side by side | API2 Broken Authentication / API4 Unrestricted Resource Consumption |
| C3 | Feed and vehicle responses return more than the UI needs (author email, vehicle `pincode`) | Observed field lists | API3 Broken Object Property Level Authorization |
| C4 | Mass assignment of credit, role or order fields | Dashboard exposes `role` and `available_credit`; orders are updatable by `PUT` | API3 / API6 |
| C5 | Admin or management functions reachable by a normal user (`/workshop/api/management/users/all`, admin video delete) | Function-level endpoints exist next to user endpoints | API5 Broken Function Level Authorization |
| C6 | `contact_mechanic` takes a URL-like input | Endpoint purpose | API7 SSRF |
| C7 | Old API versions (`v2`/`v3` OTP, `v2.7`/`v4.0` token login) still live | Spec lists several versions | API9 Improper Inventory Management |
| C8 | Long-lived JWT, inconsistent auth errors, verbose messages | Section 4 | API8 Security Misconfiguration |
| C9 | Reading other users' orders and mechanic reports by id | Orders and reports are id-keyed | API1 |

## 7. Out of scope or limits
- The chatbot/LLM challenges need a paid key (zero-cost lab).
- The spec may differ from the live API. Only the endpoints listed under "Observed" have been exercised so far.
- crAPI is a training app. These are documented challenge areas, not novel discoveries.
