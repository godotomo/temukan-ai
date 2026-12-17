import os
import secrets
import tempfile
from pathlib import Path

import pytest
from cryptography.fernet import Fernet

_test_db = Path(tempfile.gettempdir()) / f"temukan-tests-{secrets.token_hex(6)}.db"
os.environ["DATABASE_URL"] = f"sqlite:///{_test_db}"
os.environ["APP_ENV"] = "demo"
os.environ["DEBUG"] = "false"
os.environ["TEMUKAN_ADMIN_PASSWORD"] = "test-admin-password-not-for-production"
os.environ["TEMUKAN_ADMIN_SESSION_SECRET"] = secrets.token_urlsafe(48)
os.environ["TEMUKAN_KEY_ENCRYPTION_KEY"] = Fernet.generate_key().decode("ascii")
os.environ["ADMIN_COOKIE_SECURE"] = "false"


@pytest.fixture
def admin_password() -> str:
    return os.environ["TEMUKAN_ADMIN_PASSWORD"]


@pytest.fixture(scope="session", autouse=True)
def cleanup_test_database():
    yield
    try:
        from app.core.database import engine

        engine.dispose()
    except ImportError:
        pass
    _test_db.unlink(missing_ok=True)
