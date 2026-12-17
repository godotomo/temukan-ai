from cryptography.fernet import Fernet
from sqlalchemy import text
from sqlalchemy.orm import Session

from app.core.config import settings


def _fernet() -> Fernet:
    if settings.key_encryption_key is None:
        raise RuntimeError("TEMUKAN_KEY_ENCRYPTION_KEY is not configured")
    return Fernet(settings.key_encryption_key.get_secret_value().encode("ascii"))


def encrypt_agent_key(api_key: str) -> str:
    return _fernet().encrypt(api_key.encode("utf-8")).decode("ascii")


def decrypt_agent_key(ciphertext: str) -> str:
    """Use only inside trusted server-side agent code; never return this from an API."""
    return _fernet().decrypt(ciphertext.encode("ascii")).decode("utf-8")


def load_enabled_agent_credentials(db: Session, agent_slug: str) -> dict[str, str | None] | None:
    """Internal integration point. Current admin saves stay disabled until an agent runtime is reviewed."""
    row = db.execute(text("""
        SELECT provider, model, base_url, api_key_ciphertext
        FROM ai_agent_configs
        WHERE agent_slug = :agent_slug AND is_enabled = TRUE
    """), {"agent_slug": agent_slug}).mappings().first()
    if row is None:
        return None
    return {
        "provider": row["provider"],
        "model": row["model"],
        "base_url": row["base_url"],
        "api_key": decrypt_agent_key(row["api_key_ciphertext"]),
    }
