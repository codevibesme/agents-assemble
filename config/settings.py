from pydantic import ValidationError
from pydantic_settings import BaseSettings, SettingsConfigDict
from dotenv import load_dotenv

load_dotenv()


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8")

    # APP
    FASTAPI_TITLE: str
    FASTAPI_DESCRIPTION: str
    FASTAPI_VERSION: str

    # Database
    DATABASE_URL: str
    DATABASE_ECHO: bool

    # API
    OPENAI_API_KEY: str
    GOOGLE_API_KEY: str


try:
    settings = Settings()
except ValidationError as e:
    missing_fields = [err["loc"][0] for err in e.errors() if err["type"] == "missing"]
    if missing_fields:
        print("❌ Missing environment variables:")
        for field in missing_fields:
            print(f"   - {field}")
    else:
        print("❌ Invalid environment variable values detected.")
    raise SystemExit(1) from e
