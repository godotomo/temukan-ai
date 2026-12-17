from datetime import datetime
from typing import Literal
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, SecretStr


class CategoryRead(BaseModel):
    id: UUID
    slug: str
    name: str
    description: str | None = None
    sort_order: int
    model_config = ConfigDict(from_attributes=True)


class SourceRead(BaseModel):
    id: UUID
    name: str
    base_url: str
    source_type: str
    trust_level: str
    access_permission_status: str
    access_method: str = "manual"
    authority_type: str | None = None
    source_level: str | None = None
    jurisdiction_notes: str | None = None
    contact_url: str | None = None
    verification_status: str = "pending"
    update_frequency: str = "on_demand"
    content_types: list[str] = Field(default_factory=list)
    requires_human_review: bool = True
    source_code: str | None = None
    registry_version: str | None = None
    suggested_access_method: str | None = None
    source_notes: str | None = None
    organization_name: str | None = None
    last_checked_at: datetime | None = None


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
    category_slug: str | None = Field(default=None, max_length=100)
    privacy_acknowledged: bool = False


class ConversationMessage(BaseModel):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=2000)


class ConversationTurnRequest(BaseModel):
    messages: list[ConversationMessage] = Field(min_length=1, max_length=12)
    age_band: Literal["under_18", "18_24", "25_34", "35_44", "45_59", "60_plus", "prefer_not"] = "prefer_not"
    location_city: str | None = Field(default=None, max_length=80)
    category_slug: str | None = Field(default=None, max_length=100)
    external_ai_consent: bool = False


class ConversationSource(BaseModel):
    id: str
    name: str
    url: str
    verification_status: str
    access_permission_status: str
    source_kind: Literal["live_web", "catalog"] = "live_web"
    checked_at: datetime | None = None
    notes: str | None = None


class ConversationTurnRead(BaseModel):
    assistant_message: str
    category_slug: str | None = None
    summary: str
    follow_up_questions: list[str] = Field(default_factory=list, max_length=5)
    sources: list[ConversationSource] = Field(default_factory=list, max_length=8)
    search_queries: list[str] = Field(default_factory=list, max_length=6)
    checked_at: datetime | None = None
    agents: list[str]
    persisted: Literal[False] = False


class ProblemCreated(BaseModel):
    id: UUID
    status: str
    created_at: datetime
    model_config = ConfigDict(from_attributes=True)


class AdminLogin(BaseModel):
    password: SecretStr


class AgentConfigWrite(BaseModel):
    agent_slug: Literal["problem_classifier", "source_research", "evidence_summarizer"]
    provider: Literal["openai", "anthropic", "google", "openrouter", "custom"]
    model: str = Field(min_length=1, max_length=160)
    base_url: str | None = Field(default=None, max_length=500)
    api_key: SecretStr


class AgentRuntimeWrite(BaseModel):
    enabled: bool


class AgentConfigRead(BaseModel):
    agent_slug: str
    name: str
    purpose: str
    runtime_status: str
    is_enabled: bool = False
    provider: str | None = None
    model: str | None = None
    base_url: str | None = None
    key_hint: str | None = None
    configured: bool
    updated_at: datetime | None = None
