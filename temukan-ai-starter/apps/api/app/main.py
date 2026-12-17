from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from app.api.v1.routes import router as v1_router
from app.core.config import settings

app = FastAPI(title=settings.app_name, version="0.1.0", description="API-first foundation for TEMUKAN AI", debug=settings.debug)
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origin_list,
    allow_credentials=True,
    allow_methods=["GET", "POST", "PATCH", "DELETE"],
    allow_headers=["Authorization", "Content-Type", "X-Request-ID"],
)
app.include_router(v1_router, prefix=settings.api_v1_prefix)

@app.get("/", tags=["root"])
def root():
    return {"name": settings.app_name, "version": "0.1.0", "docs": "/docs", "api_prefix": settings.api_v1_prefix}
