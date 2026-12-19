from fastapi import FastAPI, HTTPException, status
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError

from app.db.session import engine


app = FastAPI(
    title="ReleaseGuard API",
    description="Release readiness and risk assessment platform",
    version="0.1.0",
)


@app.get("/health", tags=["Health"])
def health_check():
    """Check whether the API process is responding."""
    return {"status": "healthy"}


@app.get("/ready", tags=["Health"])
def readiness_check():
    """Check whether PostgreSQL is reachable."""
    try:
        with engine.connect() as connection:
            connection.execute(text("SELECT 1"))

        return {
            "status": "ready",
            "database": "connected",
        }

    except SQLAlchemyError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="Database unavailable",
        )
