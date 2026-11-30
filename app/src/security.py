import hashlib
import hmac
import os
import jwt
from fastapi import Header, HTTPException

JWT_SECRET = os.getenv("JWT_SECRET", "dev-zero-trust-secret-key")
WHATSAPP_APP_SECRET = os.getenv("WHATSAPP_APP_SECRET", "dev-whatsapp-webhook-secret")


def verify_jwt_token(authorization: str = Header(...)) -> dict:
    if not authorization.startswith("Bearer "):
        raise HTTPException(status_code=401, detail="Invalid authorization scheme")
    token = authorization.split(" ")[1]
    try:
        return jwt.decode(token, JWT_SECRET, algorithms=["HS256"])
    except jwt.PyJWTError:
        raise HTTPException(status_code=401, detail="Invalid or expired JWT token")


def verify_whatsapp_signature(raw_body: bytes, x_hub_signature_256: str = Header(None)) -> None:
    if not x_hub_signature_256 or not x_hub_signature_256.startswith("sha256="):
        raise HTTPException(status_code=401, detail="Missing or malformed webhook signature")
    expected_mac = hmac.new(
        WHATSAPP_APP_SECRET.encode("utf-8"),
        msg=raw_body,
        digestmod=hashlib.sha256,
    ).hexdigest()
    received_mac = x_hub_signature_256.split("=")[1]
    if not hmac.compare_digest(expected_mac, received_mac):
        raise HTTPException(status_code=401, detail="Webhook HMAC signature mismatch")