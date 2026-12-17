from datetime import datetime
from uuid import UUID
from pydantic import BaseModel, ConfigDict


class GovernmentSourceRead(BaseModel):
    id: UUID
    source_code: str | None
    name: str
    base_url: str
    trust_level: str
    authority_level: str
    verification_status: str
    access_method: str
    update_frequency: str
    is_active: bool
    last_verified_at: datetime | None = None
    categories: list[str]
    endpoint_count: int
    approved_enabled_endpoints: int
    model_config = ConfigDict(from_attributes=True)
