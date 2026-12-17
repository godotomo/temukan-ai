import pytest
from cryptography.fernet import Fernet
from pydantic import SecretStr

from app.core.config import settings
from app.main import validate_production_secrets


def test_production_requires_secure_cookie_and_valid_distinct_secrets(monkeypatch):
    monkeypatch.setattr(settings, "app_env", "production")
    monkeypatch.setattr(settings, "admin_password", SecretStr("random-admin-password-with-enough-length"))
    monkeypatch.setattr(settings, "admin_session_secret", SecretStr("random-session-secret-" * 3))
    monkeypatch.setattr(settings, "key_encryption_key", SecretStr(Fernet.generate_key().decode("ascii")))
    monkeypatch.setattr(settings, "admin_cookie_secure", False)
    with pytest.raises(RuntimeError, match="ADMIN_COOKIE_SECURE=true"):
        validate_production_secrets()

    monkeypatch.setattr(settings, "admin_cookie_secure", True)
    validate_production_secrets()
