# crAPI architecture (as deployed in the FinShield lab)

Source: `crAPI/deploy/docker/docker-compose.yml` and `crAPI/services/web/nginx.conf.template`, upstream commit `b5fc307` (2026-09-09).
Languages come from each service's build files (Gradle, go.mod, manage.py, requirements.txt, package.json).

```mermaid
flowchart LR
    user(["Tester on this laptop<br/>browser / Burp / Postman"])

    subgraph host["Windows host: published on 127.0.0.1 only"]
        p8888["127.0.0.1:8888 / :30080 (HTTP)"]
        p8443["127.0.0.1:8443 / :30443 (HTTPS)"]
        p8025["127.0.0.1:8025 MailHog UI"]
        p5500["127.0.0.1:5500 chatbot MCP"]
    end

    subgraph net["Docker network: internal only, not published"]
        web["crapi-web<br/>nginx + React UI<br/>(routes by path)"]
        identity["crapi-identity<br/>Java / Spring<br/>auth, JWT, users, vehicles"]
        community["crapi-community<br/>Go<br/>forum posts, coupons"]
        workshop["crapi-workshop<br/>Python / Django<br/>shop, orders, mechanics"]
        chatbot["crapi-chatbot<br/>Python, LLM-backed<br/>(no API key = limited)"]
        gateway["api.mypremiumdealership.com<br/>gateway-service, Go<br/>(simulated 3rd-party API)"]
        mailhog["mailhog<br/>catches outbound email"]
        pg[("postgresdb<br/>Postgres 14")]
        mongo[("mongodb<br/>Mongo 4.4")]
        chroma[("chromadb<br/>vector store")]
    end

    user --> p8888 & p8443 --> web
    user --> p8025 --> mailhog
    user --> p5500 --> chatbot

    web -- "/identity/*" --> identity
    web -- "/community/*" --> community
    web -- "/workshop/*" --> workshop
    web -- "/chatbot/*" --> chatbot
    web -- "/mailhog/*" --> mailhog
    web -- "/.well-known/jwks.json" --> identity

    identity --> pg & mongo
    identity -- "SMTP :1025" --> mailhog
    identity -- "API_GATEWAY_URL" --> gateway
    community --> pg & mongo
    community --> identity
    workshop --> pg & mongo
    workshop --> identity
    workshop -- "API_GATEWAY_URL" --> gateway
    chatbot --> pg & mongo & chroma
    chatbot --> identity
```

## Trust boundaries
1. **Host to Docker:** only `crapi-web`, `mailhog` (UI) and `crapi-chatbot` (MCP port 5500) are published, all bound to `${LISTEN_IP:-127.0.0.1}`. crAPI's `.env` sets `LISTEN_IP="127.0.0.1"`.
2. **nginx to backends:** every API call goes through `crapi-web`, which routes on the path prefix. The backends' own ports (8080, 8087, 8000, 5002) are not published.
3. **Backends to data stores:** Postgres and Mongo are shared by several services under a single `admin` account. This is a design weakness worth noting in Phase 2/5: there is no per-service database least privilege.

## Configuration observations (not attacks, just what the config file says)
| Observation | Where | Why it matters |
|---|---|---|
| Hard-coded secrets: `JWT_SECRET=crapi`, DB password `crapisecretpassword`, keystore `passw0rd`, `API_USER=admin@example.com` / `Admin!123` | compose `environment:` | Deliberate in a training app. In a real payments system these belong in a secrets manager. Expect to come back to this in Phase 2 (weak JWT secret). |
| `ENABLE_SHELL_INJECTION=false`, `ENABLE_LOG4J=false` | `deploy/docker/.env` | The more dangerous challenges stay off. Leave them off unless a specific challenge needs them. |
| `VERSION=latest` image tags | `deploy/docker/.env` | Not reproducible. Record the image digests we actually pulled (see findings log). |
| Chatbot provider defaults to `openai` with no key | compose | The LLM challenges won't fully work without a paid key. They are out of scope for this lab (zero-cost). |
| CPU/memory limits are set per service | compose `deploy.resources` | Useful for the 16 GB RAM budget once Wazuh is added. |
