# Compliance and standards mapping

Maps FinShield findings and controls to three frameworks. **Honesty rule for this document:** regulatory and standards claims are not stated from memory as fact. Framework *names and structure* were verified by web search on 2026-12-05 (sources at the end); **specific requirement/clause numbers are marked "TBC" (to be confirmed)** against the primary source before any external use.

## 1. OWASP API Security Top 10 (2023)
Verified: API1 Broken Object Level Authorization, API2 Broken Authentication, API6 Unrestricted Access to Sensitive Business Flows, API7 Server-Side Request Forgery (numbers confirmed). API3/API4/API5/API8/API9/API10 **names** are correct; **numbers TBC** against owasp.org/www-project-api-security.

| OWASP category | FinShield findings |
|---|---|
| API1 Broken Object Level Authorization | F1, F2 |
| API2 Broken Authentication | C2 (TBC) |
| API3 Broken Object Property Level Authorization (number TBC) | F6 |
| API4 Unrestricted Resource Consumption (number TBC) | C2 (TBC) |
| API5 Broken Function Level Authorization (number TBC) | F3, F4 |
| API6 Unrestricted Access to Sensitive Business Flows | F5 |
| API7 Server-Side Request Forgery | F7 |
| API8 Security Misconfiguration (number TBC) | F8 |
| API9 Improper Inventory Management (number TBC) | old API versions still live (noted Phase 1/2) |

## 2. PCI DSS v4.0.1
Verified: PCI DSS v4.0.1 is the current version (12 requirements, 6 goals; v4.0 mandatory since 2025-03-31). **Sub-requirement numbers are TBC** against the PCI SSC "Requirements and Testing Procedures v4.0.1".
**Applicability caveat:** PCI DSS applies to entities that store, process or transmit cardholder data. crAPI is a training app and does not handle real card data, so this mapping is **illustrative** — how these findings *would* map in a real card-handling payments API — not a compliance assessment.

| PCI DSS requirement (area) | Relevance | FinShield findings / controls |
|---|---|---|
| Req 6 — develop and maintain secure systems and software | BOLA/BFLA/validation are secure-coding failures | F1, F2, F3, F4, F5, F6; control: input validation at gateway |
| Req 7 — restrict access by business need to know (TBC) | least-privilege / object access | F1, F2, F3 |
| Req 8 — identify users and authenticate access | auth strength, session lifetime, OTP | C2, F8; control: auth rate limiting |
| Req 10 — log and monitor all access | security logging + SIEM | Phase 3 Wazuh detections; Phase 4 gateway audit log |
| Req 1 — network security controls (TBC) | perimeter / segmentation | Phase 0 loopback binding; Phase 4 gateway |

## 3. RBI — Master Direction on Digital Payment Security Controls
Verified: "Master Direction on Digital Payment Security Controls" (RBI/2020-21/74, dated 2021-02-18) exists; its areas include governance, generic security controls, the Application Security Life Cycle, the authentication framework, and fraud risk management. **Specific clause numbers are TBC** against the RBI text.
**Currency caveat (to be confirmed):** search results indicate newer RBI directions (e.g. a 2024 direction for non-bank Payment System Operators) may supersede parts of the 2021 Direction for some entity types. Confirm the current applicable direction before use.
**Applicability caveat:** the Direction applies to RBI Regulated Entities (banks, etc.); this lab is not one, so the mapping is **illustrative** of good practice in an Indian payments context.

| RBI area (name verified; clause TBC) | FinShield findings / controls |
|---|---|
| Application Security Life Cycle (secure SDLC) | F1–F6 (secure-coding failures); remediations in Phase 4 |
| Authentication Framework | C2 (OTP), F8 (session lifetime); control: auth rate limiting |
| Generic / common minimum security controls | Phase 0 isolation, Phase 4 gateway controls, security headers |
| Fraud Risk Management | F5 (credit minting) — transaction-integrity control |
| Security monitoring / incident (area, TBC) | Phase 3 Wazuh detections + Phase 4 audit logging |

## Controls-to-frameworks (the defensive side)
| FinShield control (Phase 3/4) | OWASP | PCI DSS (TBC) | RBI (TBC) |
|---|---|---|---|
| Wazuh detection rules + alerts | — (detective) | Req 10 | Security monitoring |
| Gateway: deny sensitive endpoints | API5 | Req 6/7 | App Security Life Cycle |
| Gateway: input validation | API6 | Req 6 | App Security Life Cycle |
| Gateway: anti-SSRF allow-list | API7 | Req 6 | App Security Life Cycle |
| Gateway: auth/OTP rate limiting | API2/API4 | Req 8 | Authentication Framework |
| Structured who/what/when/decision logging | — | Req 10 | Security monitoring |

## Sources (verified 2026-12-05)
- [OWASP API Security Project](https://owasp.org/www-project-api-security/)
- [PCI DSS v4.0.1 (PCI SSC highlights)](https://www.pcisecuritystandards.org/1-3-pci-dss-v4-0-highlights_approved_5-26/)
- [RBI Master Directions index](https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12032)

*Everything marked TBC must be checked against the primary source above before this mapping is used outside the lab.*
