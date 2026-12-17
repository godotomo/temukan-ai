from datetime import datetime
from uuid import UUID
from pydantic import BaseModel, ConfigDict, Field

class CategoryRead(BaseModel):
    id: UUID
    slug: str
    name: str
    description: str | None = None
    sort_order: int
    model_config = ConfigDict(from_attributes=True)

class OpportunityRead(BaseModel):
    id: UUID
    slug: str
    title: str
    summary: str
    opportunity_type: str
    publication_status: str
    verification_status: str
    opening_at: datetime | None = None
    closing_at: datetime | None = None
    application_url: str | None = None
    last_verified_at: datetime | None = None
    model_config = ConfigDict(from_attributes=True)

class ProblemCreate(BaseModel):
    problem_text: str = Field(min_length=10, max_length=10000)
    goal_text: str | None = Field(default=None, max_length=2000)
    location_code: str | None = Field(default=None, max_length=30)

class ProblemCreated(BaseModel):
    id: UUID
    status: str
    created_at: datetime
    model_config = ConfigDict(from_attributes=True)
