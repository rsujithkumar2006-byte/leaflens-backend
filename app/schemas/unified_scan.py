"""
Unified LeafLens + FruitLens Schema Definitions
Defines Pydantic models for Stage 1 Detection, Leaf Pathology, Fruit Ripeness/Quality,
and Unified Aggregated Analysis.
Adheres strictly to zero-fabrication: uninstalled/untrained models are explicitly
flagged as 'unavailable' or 'awaiting_trained_checkpoint'.
"""
from typing import Any, Dict, List, Optional
from pydantic import BaseModel, Field


class BoundingBox(BaseModel):
    x_min: float = Field(..., description="Normalized bounding box coordinate (0.0 to 1.0)")
    y_min: float = Field(..., description="Normalized bounding box coordinate (0.0 to 1.0)")
    x_max: float = Field(..., description="Normalized bounding box coordinate (0.0 to 1.0)")
    y_max: float = Field(..., description="Normalized bounding box coordinate (0.0 to 1.0)")
    label: str = Field(..., description="Detected specimen label: 'leaf' or 'fruit'")
    confidence: float = Field(..., ge=0.0, le=1.0, description="Detection confidence score")


class DetectorInfo(BaseModel):
    model_status: str = Field(
        default="unavailable",
        description="Status of Stage 1 detector ('active', 'unavailable', 'awaiting_trained_checkpoint')"
    )
    detected_objects: List[BoundingBox] = Field(
        default_factory=list,
        description="Bounding boxes of detected specimens in image"
    )
    message: Optional[str] = Field(
        default="Specimen detection model (Stage 1 ROI) awaiting trained checkpoint. Direct whole-image foliage analysis applied.",
        description="Informative status message regarding detection capability"
    )


class RipenessAssessment(BaseModel):
    stage: str = Field(..., description="'unripe', 'ripe', or 'overripe'")
    label: str = Field(..., description="Human-readable ripeness description")
    confidence_pct: str = Field(..., description="Ripeness classification confidence percentage")
    observable_indicators: List[str] = Field(default_factory=list, description="Visual surface color and texture cues")


class SurfaceQualityAssessment(BaseModel):
    condition: str = Field(..., description="'clean', 'blemished', 'bruised', or 'visible_decay'")
    label: str = Field(..., description="Human-readable quality description")
    confidence_pct: str = Field(..., description="Quality classification confidence percentage")
    visible_defects: List[str] = Field(default_factory=list, description="Identified observable surface defects")


class FruitAnalysisReport(BaseModel):
    status: str = Field(default="unavailable", description="'active' or 'unavailable'")
    model_status: str = Field(default="awaiting_trained_checkpoint", description="Model training/loading status")
    prediction_available: bool = Field(default=False, description="Whether fruit prediction is available")
    message: Optional[str] = Field(
        default="FruitLens model awaiting trained checkpoint. No fruit analysis performed.",
        description="Detailed status message"
    )
    detected: bool = Field(default=False, description="Whether fruit specimens were detected")
    species: Optional[str] = None
    variety: Optional[str] = None
    ripeness: Optional[RipenessAssessment] = None
    surface_quality: Optional[SurfaceQualityAssessment] = None
    scientific_disclaimer: str = Field(
        default=(
            "Fruit assessment is based strictly on observable external visual evidence (surface color, skin texture, visible lesions). "
            "RGB photography cannot assess internal sugar content (°Brix), acidity, firmness, internal decay, or post-harvest shelf life."
        ),
        description="Scientific limitation notice"
    )


class LeafPredictionItem(BaseModel):
    rank: int
    class_name: str
    species: str
    condition: str
    is_healthy: bool
    confidence: float
    confidence_pct: str


class MedicineOption(BaseModel):
    type: str = Field(default="Organic", description="'Organic', 'Biological', or 'Chemical'")
    name: str
    purpose: str = ""
    how_to_use: str = ""
    safety_note: str = ""


class LeafAnalysisReport(BaseModel):
    status: str = Field(default="active", description="'active' or 'awaiting_trained_checkpoint'")
    prediction: Optional[str] = Field(default=None, description="Binary prediction: 'HEALTHY', 'SICK', or None")
    species: Optional[str] = None
    diagnosis: Optional[str] = None
    is_healthy: Optional[bool] = None
    confidence: Optional[float] = None
    confidence_pct: Optional[str] = None
    confidence_tier: Optional[str] = None
    outcome: Optional[str] = Field(default=None, description="Zero-Guess outcome: HIGH_CONFIDENCE, LOW_CONFIDENCE, POOR_IMAGE_QUALITY, UNKNOWN_OBJECT, AMBIGUOUS_RESULT")
    safety_verdict: Optional[str] = Field(default=None, description="'ACCEPTED' or 'REJECTED'")
    user_message: Optional[str] = None
    calibrated_confidence: Optional[float] = None
    confidence_margin: Optional[float] = None
    why: Optional[str] = None
    actions: List[str] = Field(default_factory=list)
    maintenance: List[str] = Field(default_factory=list)
    recovery: List[str] = Field(default_factory=list)
    medicine_plan: List[MedicineOption] = Field(default_factory=list)
    medicine_summary: Optional[str] = None
    expert_advice_needed: bool = False
    voice_summary: Optional[str] = None
    db_verified: bool = False
    db_source: Optional[str] = None
    symptoms_from_db: Optional[List[str]] = None
    plant_profile: Optional[Dict[str, Any]] = None
    top_predictions: List[LeafPredictionItem] = Field(default_factory=list)


class OverallScanSummary(BaseModel):
    scan_mode: str = Field(
        default="foliage_only",
        description="Unified scan mode: 'foliage_only', 'fruit_only', 'mixed', or 'unlocalized'"
    )
    specimen_detected: str = Field(
        default="Foliage (Direct Leaf Analysis)",
        description="Human-readable identification of detected specimen categories"
    )
    total_leaves_detected: int = Field(default=1, ge=0)
    total_fruits_detected: int = Field(default=0, ge=0)
    summary: str = Field(..., description="High-level diagnostic summary")
