"""
LeafLens AI - Core Application Settings and Configuration
"""
import os
from pathlib import Path
from typing import List
from dotenv import load_dotenv
from pydantic import BaseModel

_ENV_PATH = Path(__file__).resolve().parent.parent.parent / ".env"
if _ENV_PATH.exists():
    load_dotenv(dotenv_path=_ENV_PATH, override=False)


class Settings(BaseModel):
    PROJECT_NAME: str = "LeafLens AI"
    VERSION: str = "1.0.0"
    API_V1_STR: str = "/api/v1"
    DESCRIPTION: str = (
        "Global AI platform backend for plant identification, leaf detection, "
        "and plant disease analysis."
    )
    # Allowed CORS Origins
    CORS_ORIGINS: List[str] = [
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "https://elaborate-swan-f7a882.netlify.app",
        "https://*.hf.space",
        "*",  # Beta only — remove wildcard for production
    ]
    # Maximum allowed upload size (10 MB)
    MAX_UPLOAD_SIZE_BYTES: int = 10 * 1024 * 1024
    ALLOWED_IMAGE_TYPES: List[str] = [
        "image/jpeg",
        "image/png",
        "image/webp",
    ]

    # Trained Model Paths (D:\LeafLens-AI\models\)
    MODEL_DIR: Path = Path(os.getenv("LEAFLENS_MODEL_DIR", r"D:\LeafLens-AI\models"))
    CHECKPOINT_PATH: Path = Path(os.getenv("LEAFLENS_CHECKPOINT_PATH", r"D:\LeafLens-AI\models\best_mobilenetv3_small.pth"))
    BINARY_MODEL_PATH: Path = Path(os.getenv("LEAFLENS_BINARY_MODEL_PATH", r"D:\LeafLens-AI\models\v3_binary_20261209.pth"))
    BINARY_MODE: bool = os.getenv("LEAFLENS_BINARY_MODE", "true").lower() in ("1", "true", "yes")
    ENERGY_OOD_THRESHOLD: float = float(os.getenv("LEAFLENS_ENERGY_OOD_THRESHOLD", "-0.70"))
    MAX_CANOPY_COMPONENTS: int = int(os.getenv("LEAFLENS_MAX_CANOPY_COMPONENTS", "35"))
    QUALITY_BLUR_THRESHOLD: float = float(os.getenv("LEAFLENS_QUALITY_BLUR_THRESHOLD", "10.0"))
    QUALITY_MIN_LUMINANCE: float = float(os.getenv("LEAFLENS_QUALITY_MIN_LUMINANCE", "15.0"))
    QUALITY_MAX_LUMINANCE: float = float(os.getenv("LEAFLENS_QUALITY_MAX_LUMINANCE", "240.0"))
    QUALITY_MIN_CONTRAST: float = float(os.getenv("LEAFLENS_QUALITY_MIN_CONTRAST", "8.0"))
    QUALITY_BLUR_WARNING_THRESHOLD: float = float(os.getenv("LEAFLENS_QUALITY_BLUR_WARNING_THRESHOLD", "20.0"))
    GEMINI_API_KEY: str = os.getenv("GEMINI_API_KEY", "")
    CLASS_MAPPING_PATH: Path = Path(os.getenv("LEAFLENS_CLASS_MAPPING_PATH", r"D:\LeafLens-AI\models\class_to_idx.json"))
    MODEL_CONFIG_PATH: Path = Path(os.getenv("LEAFLENS_MODEL_CONFIG_PATH", r"D:\LeafLens-AI\models\model_config.json"))


settings = Settings()
