from contextlib import asynccontextmanager

from cryptography.fernet import Fernet
from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from starlette.middleware.sessions import SessionMiddleware

from app.api.v1.routes import router as v1_router
from app.core.config import settings
from app.core.database import engine, initialize_demo_store


def validate_production_secrets() -> None:
    if settings.app_env.lower() not in {"production", "prod"}:
        return
    password = settings.admin_password.get_secret_value() if settings.admin_password else ""
    session_secret = settings.admin_session_secret.get_secret_value() if settings.admin_session_secret else ""
    encryption_key = settings.key_encryption_key.get_secret_value() if settings.key_encryption_key else ""
    if len(password) < 24 or len(session_secret) < 32:
        raise RuntimeError("Production requires a unique admin password (24+ characters) and session secret (32+ characters).")
    if not settings.admin_cookie_secure:
        raise RuntimeError("Production requires ADMIN_COOKIE_SECURE=true (HTTPS).")
    try:
        Fernet(encryption_key.encode("ascii"))
    except (ValueError, UnicodeEncodeError):
        raise RuntimeError("TEMUKAN_KEY_ENCRYPTION_KEY must be a valid Fernet key.") from None
    if password == session_secret or password == encryption_key or session_secret == encryption_key:
        raise RuntimeError("Production admin, session, and encryption secrets must all be distinct.")


@asynccontextmanager
async def lifespan(_: FastAPI):
    validate_production_secrets()
    if engine.dialect.name == "sqlite":
        initialize_demo_store()
    yield


app = FastAPI(
    title=settings.app_name,
    version="0.1.0",
    description="API-first foundation for TEMUKAN AI",
    debug=settings.debug,
    lifespan=lifespan,
)
@app.exception_handler(RequestValidationError)
async def safe_validation_error(_: Request, exc: RequestValidationError):
    # Never echo request values; admin payloads may contain API keys or passwords.
    detail = [
        {"loc": list(error.get("loc", ())), "msg": error.get("msg", "Invalid value"), "type": error.get("type", "value_error")}
        for error in exc.errors()
    ]
    return JSONResponse(status_code=422, content={"detail": detail})


app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "DELETE"],
    allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
)
app.add_middleware(
    SessionMiddleware,
    secret_key=(
        settings.admin_session_secret.get_secret_value()
        if settings.admin_session_secret
        else "disabled-until-admin-session-secret-is-configured"
    ),
    session_cookie="temukan_admin_session",
    max_age=3600,
    same_site="strict",
    https_only=settings.admin_cookie_secure,
)
app.include_router(v1_router, prefix=settings.api_v1_prefix)


@app.get("/", tags=["root"])
def root():
    return {
        "name": settings.app_name,
        "version": "0.1.0",
        "docs": "/docs",
        "api_prefix": settings.api_v1_prefix,
        "mode": "sqlite-demo" if engine.dialect.name == "sqlite" else "postgresql",
    }
