"""FinShield Phase 1: create two lab test users and record baseline (legitimate) traffic.

Only talks to crAPI on 127.0.0.1. Credentials are generated once and kept in the
git-ignored .env file. Tokens are redacted from saved evidence.

Usage: python scripts/recon_baseline.py
"""
import json
import pathlib
import re
import secrets
import string
import urllib.error
import urllib.request
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parent.parent
ENV = ROOT / ".env"
EVIDENCE = ROOT / "evidence" / "phase1-baseline-traffic.md"
BASE = "http://127.0.0.1:8888"
MAILHOG = "http://127.0.0.1:8025"

assert BASE.startswith("http://127.0.0.1"), "lab target must be loopback"


def utc() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def load_env() -> dict:
    if not ENV.exists():
        ENV.write_text((ROOT / ".env.example").read_text(encoding="utf-8"), encoding="utf-8")
    env = {}
    for line in ENV.read_text(encoding="utf-8").splitlines():
        if "=" in line and not line.lstrip().startswith("#"):
            k, v = line.split("=", 1)
            env[k.strip()] = v.strip()
    return env


def save_env(updates: dict) -> None:
    lines = ENV.read_text(encoding="utf-8").splitlines()
    out = []
    for line in lines:
        k = line.split("=", 1)[0].strip()
        out.append(f"{k}={updates[k]}" if k in updates and "=" in line else line)
    ENV.write_text("\n".join(out) + "\n", encoding="utf-8")


def gen_password() -> str:
    # crAPI requires upper, lower, digit and special character
    pool = string.ascii_letters + string.digits
    return "Fs!" + secrets.choice(string.ascii_uppercase) + "".join(secrets.choice(pool) for _ in range(12)) + "9a"


def call(method, path, body=None, token=None, base=BASE):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(base + path, data=data, method=method)
    req.add_header("Content-Type", "application/json")
    if token:
        req.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(req, timeout=20) as r:
            raw = r.read().decode("utf-8", "replace")
            return r.status, raw
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")


def redact(text: str, secrets_to_hide) -> str:
    text = re.sub(r"eyJ[\w-]+\.[\w-]+\.[\w-]+", "<JWT-REDACTED>", text)
    for s in secrets_to_hide:
        if s:
            text = text.replace(s, "<REDACTED>")
    return text


def main():
    env = load_env()
    updates = {}
    for who in ("A", "B"):
        if not env.get(f"CRAPI_USER_{who}_EMAIL"):
            updates[f"CRAPI_USER_{who}_EMAIL"] = f"user{who.lower()}@finshield.test"
            updates[f"CRAPI_USER_{who}_PASSWORD"] = gen_password()
    if updates:
        save_env(updates)
        env.update(updates)

    hide = [env["CRAPI_USER_A_PASSWORD"], env["CRAPI_USER_B_PASSWORD"]]
    log = [f"# Phase 1 baseline traffic\n\nRecorded {utc()} against {BASE}. Passwords and JWTs are redacted.\n"]

    def record(label, method, path, status, body_sent, resp):
        sent = redact(json.dumps(body_sent), hide) if body_sent is not None else ""
        shown = redact(resp, hide)
        if len(shown) > 1500:
            shown = shown[:1500] + " ...[truncated]"
        log.append(f"## {label}\n`{method} {path}` -> **{status}**\n\nRequest body: `{sent}`\n\n```\n{shown}\n```\n")

    tokens = {}
    for i, who in enumerate(("A", "B")):
        email, pw = env[f"CRAPI_USER_{who}_EMAIL"], env[f"CRAPI_USER_{who}_PASSWORD"]
        body = {"name": f"FinShield User {who}", "email": email,
                "number": f"90000000{i}{i}", "password": pw}
        st, r = call("POST", "/identity/api/auth/signup", body)
        record(f"User {who}: signup", "POST", "/identity/api/auth/signup", st, body, r)
        body = {"email": email, "password": pw}
        st, r = call("POST", "/identity/api/auth/login", body)
        record(f"User {who}: login", "POST", "/identity/api/auth/login", st, body, r)
        try:
            tokens[who] = json.loads(r).get("token")
        except ValueError:
            tokens[who] = None
        for path in ("/identity/api/v2/user/dashboard", "/identity/api/v2/vehicle/vehicles",
                     "/community/api/v2/community/posts/recent", "/workshop/api/shop/products",
                     "/workshop/api/shop/orders/all"):
            st, r = call("GET", path, token=tokens[who])
            record(f"User {who}: {path}", "GET", path, st, None, r)

    # Unauthenticated probe of the same endpoints: does auth actually get enforced?
    for path in ("/identity/api/v2/user/dashboard", "/workshop/api/shop/products",
                 "/community/api/v2/community/posts/recent"):
        st, r = call("GET", path)
        record(f"No token: {path}", "GET", path, st, None, r)

    # Which emails did crAPI send (signup sends vehicle VIN + pincode)?
    st, r = call("GET", "/api/v2/messages", base=MAILHOG)
    try:
        msgs = json.loads(r)["items"]  # MailHog v2 API wraps messages in "items"
        subjects = [(m["Content"]["Headers"].get("To"), m["Content"]["Headers"].get("Subject")) for m in msgs]
    except (ValueError, KeyError, TypeError):
        subjects = r[:300]
    log.append(f"## MailHog inbox\n`GET {MAILHOG}/api/v2/messages` -> **{st}**\n\n```\n{subjects}\n```\n")

    EVIDENCE.write_text("\n".join(log), encoding="utf-8")
    print("tokens obtained:", {k: bool(v) for k, v in tokens.items()})
    print("evidence:", EVIDENCE)


if __name__ == "__main__":
    main()
