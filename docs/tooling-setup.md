# Tooling setup (Phase 1)

| Tool | Version | Installed via |
|---|---|---|
| Burp Suite Community | 2026.3.3 | `winget install PortSwigger.BurpSuite.Community` (installer hash verified by winget) |
| Postman | 12.39.5 | `winget install Postman.Postman` (installer hash verified by winget) |

## Burp Suite: lab configuration
1. Start a **temporary project** with **Burp defaults**.
2. The proxy listener stays on `127.0.0.1:8080`. That port is free on the host, because crAPI's identity service uses 8080 only inside Docker.
3. **Target > Scope:** add `http://127.0.0.1:8888` and `https://127.0.0.1:8443` as URL prefixes. Then in Burp's proxy settings enable "Don't send items to Proxy history or live tasks if out of scope". This keeps unrelated browsing out of the evidence.
4. **Proxy > Intercept:** leave intercept **off** and use HTTP history.
5. Open Burp's **embedded browser** (Proxy > Open browser) and go to `http://127.0.0.1:8888`. No certificate or system proxy changes are needed.

## Postman: lab configuration
1. Import `postman/FinShield-crAPI.postman_collection.json` and `postman/FinShield-lab.postman_environment.json`.
2. Select the environment **FinShield lab (localhost)**, then fill `user_a_*` / `user_b_*` from your local `.env`. Postman stores those as secret-type values. Don't export the environment after filling it.
3. Run **Identity / Auth > POST login**. Its test script stores the JWT in `token_a`. Set `token_slot` to `token_b` and switch the body to user B's details to capture the second token.
4. Every request uses `{{base_url}}` (`http://127.0.0.1:8888`). Never point it anywhere else.
