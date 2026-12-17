from sqlalchemy import text
from sqlalchemy.orm import Session


def list_sources(db: Session, category: str | None = None, limit: int = 50, offset: int = 0):
    rows = db.execute(text("""
        SELECT s.id, s.source_code, s.name, s.base_url, s.trust_level,
               s.authority_level, s.verification_status, s.access_method,
               s.update_frequency, s.is_active, s.last_verified_at,
               COALESCE(array_agg(DISTINCT c.slug) FILTER (WHERE c.slug IS NOT NULL), ARRAY[]::varchar[]) AS categories,
               COUNT(DISTINCT se.id) AS endpoint_count,
               COUNT(DISTINCT se.id) FILTER (WHERE se.is_enabled AND se.permission_status IN ('approved','not_required')) AS approved_enabled_endpoints
        FROM sources s
        LEFT JOIN source_categories sc ON sc.source_id=s.id
        LEFT JOIN categories c ON c.id=sc.category_id
        LEFT JOIN source_endpoints se ON se.source_id=s.id
        WHERE (:category IS NULL OR EXISTS (
          SELECT 1 FROM source_categories sc2 JOIN categories c2 ON c2.id=sc2.category_id
          WHERE sc2.source_id=s.id AND c2.slug=:category
        ))
        GROUP BY s.id
        ORDER BY s.name
        LIMIT :limit OFFSET :offset
    """), {"category": category, "limit": limit, "offset": offset}).mappings().all()
    return [dict(row) for row in rows]
