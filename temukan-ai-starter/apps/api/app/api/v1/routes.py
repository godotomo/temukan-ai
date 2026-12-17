from datetime import datetime, timezone
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy import text
from sqlalchemy.orm import Session
from app.core.database import get_db
from app.modules.schemas import CategoryRead, OpportunityRead, ProblemCreate, ProblemCreated
from app.modules.government_sources.schemas import GovernmentSourceRead
from app.modules.government_sources.service import list_sources

router = APIRouter()

@router.get("/health/live", tags=["health"])
def liveness():
    return {"status": "alive"}

@router.get("/health/ready", tags=["health"])
def readiness(db: Session = Depends(get_db)):
    try:
        db.execute(text("SELECT 1"))
    except Exception as exc:
        raise HTTPException(status_code=503, detail="Database is not ready") from exc
    return {"status": "ready", "database": "connected"}

@router.get("/categories", response_model=list[CategoryRead], tags=["catalog"])
def list_categories(db: Session = Depends(get_db)):
    rows = db.execute(text("""
        SELECT id, slug, name, description, sort_order FROM categories
        WHERE is_active = TRUE ORDER BY sort_order, name
    """)).mappings().all()
    return [dict(row) for row in rows]


@router.get("/government-sources", response_model=list[GovernmentSourceRead], tags=["government-sources"])
def get_government_sources(
    category: str | None = Query(default=None, max_length=100),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
):
    """Read-only source registry. Endpoint fetching is not exposed publicly."""
    return list_sources(db, category=category, limit=limit, offset=offset)

@router.get("/opportunities", response_model=list[OpportunityRead], tags=["opportunities"])
def list_opportunities(
    category: str | None = Query(default=None, max_length=100),
    region_code: str | None = Query(default=None, max_length=30),
    limit: int = Query(default=20, ge=1, le=100),
    offset: int = Query(default=0, ge=0),
    db: Session = Depends(get_db),
):
    query = text("""
        SELECT DISTINCT o.id, o.slug, o.title, o.summary, o.opportunity_type,
          o.publication_status, o.verification_status, o.opening_at, o.closing_at,
          o.application_url, o.last_verified_at
        FROM opportunities o
        LEFT JOIN opportunity_categories oc ON oc.opportunity_id = o.id
        LEFT JOIN categories c ON c.id = oc.category_id
        LEFT JOIN opportunity_regions r ON r.opportunity_id = o.id
        WHERE o.publication_status = 'published'
          AND (o.closing_at IS NULL OR o.closing_at >= :now)
          AND (:category IS NULL OR c.slug = :category)
          AND (:region_code IS NULL OR r.province_code = :region_code
            OR r.regency_code = :region_code OR r.district_code = :region_code
            OR r.village_code = :region_code OR r.scope_type IN ('national','online'))
        ORDER BY o.last_verified_at DESC NULLS LAST, o.title
        LIMIT :limit OFFSET :offset
    """)
    rows = db.execute(query, {
        "now": datetime.now(timezone.utc), "category": category,
        "region_code": region_code, "limit": limit, "offset": offset,
    }).mappings().all()
    return [dict(row) for row in rows]

@router.post("/problems", response_model=ProblemCreated, status_code=201, tags=["problems"])
def create_problem(payload: ProblemCreate, db: Session = Depends(get_db)):
    # No user_id accepted from client. Add verified auth before associating private data to an account.
    row = db.execute(text("""
        INSERT INTO user_problems(problem_text, goal_text, location_code, status)
        VALUES (:problem_text, :goal_text, :location_code, 'draft')
        RETURNING id, status, created_at
    """), payload.model_dump()).mappings().one()
    db.commit()
    return dict(row)
