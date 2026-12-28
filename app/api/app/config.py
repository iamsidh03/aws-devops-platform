from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """All configuration, read from environment variables (12-factor)."""

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "task-api"
    environment: str = "local"
    log_level: str = "INFO"

    # Fraction (0.0-1.0) of /api requests to fail with 503, for canary and chaos testing
    fault_error_rate: float = 0.0

    db_host: str = "localhost"
    db_port: int = 5432
    db_name: str = "tasks"
    db_user: str = "tasks"
    db_password: str  # required: no default for secrets

    # Full URL override, used by tests (e.g. SQLite)
    database_url_override: str | None = None

    @property
    def database_url(self) -> str:
        if self.database_url_override:
            return self.database_url_override
        return (
            f"postgresql+psycopg://{self.db_user}:{self.db_password}"
            f"@{self.db_host}:{self.db_port}/{self.db_name}"
        )


@lru_cache
def get_settings() -> Settings:
    return Settings()
