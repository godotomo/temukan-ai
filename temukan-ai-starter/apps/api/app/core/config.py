from pydantic import Field, SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "Temukan AI API"
    app_env: str = "development"
    debug: bool = False
    api_v1_prefix: str = "/api/v1"
    database_url: str = "postgresql+psycopg://temukan_app:change_me@localhost:5432/temukan"
    cors_origins: str = "http://localhost:3000"
    admin_password: SecretStr | None = Field(default=None, validation_alias="TEMUKAN_ADMIN_PASSWORD")
    admin_session_secret: SecretStr | None = Field(default=None, validation_alias="TEMUKAN_ADMIN_SESSION_SECRET")
    key_encryption_key: SecretStr | None = Field(default=None, validation_alias="TEMUKAN_KEY_ENCRYPTION_KEY")
    admin_cookie_secure: bool = False
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    @property
    def cors_origin_list(self) -> list[str]:
        return [item.strip() for item in self.cors_origins.split(",") if item.strip()]


settings = Settings()
