# FinShield — executive summary

**What it is.** A self-contained lab that runs the full defender's loop — understand, test, detect, fix, govern — against [OWASP crAPI](https://github.com/OWASP/crAPI), a deliberately vulnerable fintech-style API. Everything runs locally on one laptop, bound to `127.0.0.1`, at zero cost.

**What was done (and proven).**
- **Isolated lab (Phase 0).** crAPI's 10 services in Docker, verified reachable only on loopback by a repeatable check (`scripts/check-exposure.ps1`).
- **Attack surface mapped (Phase 1).** 44 API operations, roles, data flows; 9 test candidates drawn up.
- **8 findings confirmed (Phase 2).** Each with a real request/response, a payments-context impact, and a severity rating — plus one honest negative (mass assignment not vulnerable) and one inconclusive (OTP throttling). Reproducible via `scripts/phase2_tests.py`.
- **Detections built (Phase 3).** A Wazuh manager ingests crAPI's logs; 8 custom rules fire on replayed attacks, tuned to cut noise (401 alerts 18 → 0 while keeping the burst alert).
- **Hardening with before/after (Phase 4).** A reverse-proxy gateway mitigates 5 of the findings — measured: F3/F4 → 403, F5/F7 → 400, OTP brute → 429 — while the one finding a proxy *cannot* fix (BOLA) is left open with a code-level recommendation. Gateway block decisions feed back into Wazuh.
- **Governance (Phase 5).** A risk register, severity ratings, and an OWASP / PCI-DSS / RBI mapping with every unverified clause marked "to be confirmed".

**Headline results.**

| Metric | Value |
|---|---|
| API operations mapped | 44 |
| Findings confirmed (with evidence) | 8 |
| High-risk findings | 5 |
| Detection rules firing | 8 |
| Findings mitigated by hardening (before/after) | 5 of 8 |
| Findings needing a code fix only | F1, F2, F6 |

**The one-line takeaway.** FinShield shows an end-to-end API-security capability on a real vulnerable target: finding evidence-backed flaws, writing detections that fire, applying controls that measurably work, and mapping it all to risk and compliance — honestly, including what each step does *not* cover.

---

## Limitations (read before citing any result)
- **crAPI is a training app, not a bank.** It handles no real money or card data. All findings correspond to crAPI's **documented challenges** and are **not novel discoveries**.
- **No "fixed" claims for code.** The Phase 4 gateway provides **compensating controls** (verified before/after). crAPI's own code is unchanged, so it is still vulnerable if reached directly on `:8888`. The true code-level fixes (ownership checks, DTOs, JWT lifetime) are **recommendations, not implemented or re-tested**.
- **Detection is access-log-scoped.** Phase 3 rules see request path/status, not bodies or user identity, so body-dependent abuse (F5) and true cross-user proof (F1/F2) are detection **gaps** — partly closed in Phase 4 by the gateway's decision log. Source IP collapses to the Docker gateway in this lab.
- **Standards claims are bounded.** OWASP category names are correct and API1/2/6/7 numbers verified; other numbers and all PCI-DSS/RBI clause numbers are marked **"to be confirmed"** against the primary sources. PCI-DSS/RBI mappings are **illustrative**, since the lab is not a regulated card-handling entity.
- **One inconclusive result.** OTP brute-force (C2) showed no throttling across 40 attempts but returned server errors, so it is **not confirmed** as brute-forceable; recorded as to-be-confirmed.
- **Resource-bounded Wazuh.** On 16 GB RAM the lab runs the Wazuh **manager only** (~270 MiB); the indexer and dashboard are documented but not deployed.
- **Not run against anything but crAPI**, which the operator owns and runs locally. No system the operator does not own was ever a target.

## Resume-ready claims (fill N from this repo)
- Built a local API-security lab on OWASP crAPI; tested **9** candidate weaknesses across the OWASP API Top 10 and confirmed **8** with evidence-backed findings and severity ratings.
- Wrote and tuned **8** Wazuh detection rules for the observed attack behaviours, with documented true positives and detection gaps.
- Implemented and **before/after-tested** hardening controls (endpoint authz, input validation, anti-SSRF, rate limiting, security logging), mitigating **5** findings at a reverse-proxy gateway.
- Produced a risk register and an OWASP / PCI-DSS / RBI control mapping, with unverified claims flagged for confirmation.
