"""Create a private local SQLite demo environment on first run."""
from __future__ import annotations

import base64
import os
import secrets
from pathlib import Path

ENV_FILE = Path(__file__).resolve().parent / ".env"


def main() -> None:
    if ENV_FILE.exists():
        print(f"Environment lokal sudah ada: {ENV_FILE}")
        print("Tidak mengubah atau menampilkan ulang kata sandi yang tersimpan.")
        return

    admin_password = secrets.token_urlsafe(24)
    session_secret = secrets.token_urlsafe(48)
    encryption_key = base64.urlsafe_b64encode(secrets.token_bytes(32)).decode("ascii")
    contents = "\n".join([
        "APP_NAME=Temukan AI API",
        "APP_ENV=development",
        "DEBUG=true",
        "API_V1_PREFIX=/api/v1",
        "DATABASE_URL=sqlite:///./temukan_demo.db",
        "CORS_ORIGINS=http://localhost:3000,http://127.0.0.1:3000",
        f"TEMUKAN_ADMIN_PASSWORD={admin_password}",
        f"TEMUKAN_ADMIN_SESSION_SECRET={session_secret}",
        f"TEMUKAN_KEY_ENCRYPTION_KEY={encryption_key}",
        "ADMIN_COOKIE_SECURE=false",
        "",
    ])
    descriptor = os.open(ENV_FILE, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
        handle.write(contents)
    print(f"File konfigurasi lokal dibuat: {ENV_FILE}")
    print("Simpan kata sandi admin berikut untuk login ke /admin (ditampilkan hanya pada pembuatan pertama):")
    print(admin_password)
    print("API key provider tidak dibuat otomatis. Tambahkan sendiri melalui /admin bila ingin mengaktifkan AI/live web search.")


if __name__ == "__main__":
    main()
