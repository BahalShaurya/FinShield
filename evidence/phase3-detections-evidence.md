# Phase 3 detection evidence

Real alerts from the Wazuh manager (`/var/ossec/logs/alerts/alerts.json`) when the Phase 3 attack replay ran against crAPI. Emails redacted. Each block is one alert; `data` shows the decoded request, `full_log` the nginx line that triggered it.

## F4 — rule 100111 (level 12)
```json
{
  "timestamp": "2026-12-03T21:07:39.644+0000",
  "rule": {
    "id": "100111",
    "level": 12,
    "description": "FinShield F4: admin endpoint invoked (possible missing role gate)",
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "bfla",
      "admin_action",
      "attack",
      "owasp_api_bfla"
    ]
  },
  "data": {
    "protocol": "DELETE",
    "srcip": "172.18.0.1",
    "id": "404",
    "url": "/identity/api/v2/admin/videos/3"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:38 +0000] \"DELETE /identity/api/v2/admin/videos/3 HTTP/1.1\" 404 92 \"-\" \"Python-urllib/3.11\""
}
```

## F3 — rule 100110 (level 10)
```json
{
  "timestamp": "2026-12-03T21:07:39.644+0000",
  "rule": {
    "id": "100110",
    "level": 10,
    "description": "FinShield F3: customer-list endpoint accessed (BFLA/data exposure)",
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "bfla",
      "data_exposure",
      "attack",
      "owasp_api_bfla"
    ]
  },
  "data": {
    "protocol": "GET",
    "srcip": "172.18.0.1",
    "id": "200",
    "url": "/workshop/api/management/users/all"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:38 +0000] \"GET /workshop/api/management/users/all HTTP/1.1\" 200 1031 \"-\" \"Python-urllib/3.11\""
}
```

## F7 — rule 100112 (level 10)
```json
{
  "timestamp": "2026-12-03T21:07:39.644+0000",
  "rule": {
    "id": "100112",
    "level": 10,
    "description": "FinShield F7: contact_mechanic called (SSRF sink; target URL not in access log)",
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "ssrf",
      "attack",
      "owasp_api_ssrf"
    ]
  },
  "data": {
    "protocol": "POST",
    "srcip": "172.18.0.1",
    "id": "200",
    "url": "/workshop/api/merchant/contact_mechanic"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:38 +0000] \"POST /workshop/api/merchant/contact_mechanic HTTP/1.1\" 200 14034 \"-\" \"Python-urllib/3.11\""
}
```

## F1 — rule 100113 (level 8)
```json
{
  "timestamp": "2026-12-03T21:07:39.644+0000",
  "rule": {
    "id": "100113",
    "level": 8,
    "description": "FinShield F1: vehicle-location object accessed (BOLA candidate; owner not in log)",
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "bola",
      "sensitive_object",
      "owasp_api_bola"
    ]
  },
  "data": {
    "protocol": "GET",
    "srcip": "172.18.0.1",
    "id": "200",
    "url": "/identity/api/v2/vehicle/5b90d902-f90d-43e1-be48-5b308e3a7263/location"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:38 +0000] \"GET /identity/api/v2/vehicle/5b90d902-f90d-43e1-be48-5b308e3a7263/location HTTP/1.1\" 200 195 \"-\" \"Python-urllib/3.11\""
}
```

## F2 — rule 100121 (level 12)
```json
{
  "timestamp": "2026-12-03T21:07:39.644+0000",
  "rule": {
    "id": "100121",
    "level": 12,
    "description": "FinShield F2: order-ID enumeration (8+ order fetches/20s from one source)",
    "frequency": 8,
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "bola",
      "enumeration",
      "attack",
      "owasp_api_bola"
    ]
  },
  "data": {
    "protocol": "GET",
    "srcip": "172.18.0.1",
    "id": "200",
    "url": "/workshop/api/shop/orders/6"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:39 +0000] \"GET /workshop/api/shop/orders/6 HTTP/1.1\" 200 571 \"-\" \"Python-urllib/3.11\""
}
```

## C2 — rule 100131 (level 12)
```json
{
  "timestamp": "2026-12-03T21:07:39.646+0000",
  "rule": {
    "id": "100131",
    "level": 12,
    "description": "FinShield C2: OTP brute-force (10+ check-otp/30s from one source)",
    "frequency": 10,
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "authentication",
      "brute_force",
      "attack",
      "owasp_api_auth"
    ]
  },
  "data": {
    "protocol": "POST",
    "srcip": "172.18.0.1",
    "id": "500",
    "url": "/identity/api/auth/v3/check-otp"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:39 +0000] \"POST /identity/api/auth/v3/check-otp HTTP/1.1\" 500 45 \"-\" \"Python-urllib/3.11\""
}
```

## 401 burst — rule 100141 (level 10)
```json
{
  "timestamp": "2026-12-03T21:07:41.646+0000",
  "rule": {
    "id": "100141",
    "level": 10,
    "description": "FinShield: 401 burst (15+/30s from one source) - auth scanning / token spray",
    "frequency": 15,
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "authentication_failed",
      "attack"
    ]
  },
  "data": {
    "protocol": "GET",
    "srcip": "172.18.0.1",
    "id": "401",
    "url": "/workshop/api/shop/products"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:39 +0000] \"GET /workshop/api/shop/products HTTP/1.1\" 401 49 \"-\" \"Python-urllib/3.11\""
}
```

## 404 burst — rule 100151 (level 8)
```json
{
  "timestamp": "2026-12-03T21:07:41.646+0000",
  "rule": {
    "id": "100151",
    "level": 8,
    "description": "FinShield: 404 burst (20+/30s from one source) - resource / endpoint scanning",
    "frequency": 20,
    "firedtimes": 1,
    "groups": [
      "finshield",
      "crapi",
      "web_scan",
      "attack"
    ]
  },
  "data": {
    "protocol": "GET",
    "srcip": "172.18.0.1",
    "id": "404",
    "url": "/workshop/api/shop/doesnotexist35969"
  },
  "full_log": "172.18.0.1 - - [03/Dec/2026:21:07:39 +0000] \"GET /workshop/api/shop/doesnotexist35969 HTTP/1.1\" 404 195 \"-\" \"Python-urllib/3.11\""
}
```
