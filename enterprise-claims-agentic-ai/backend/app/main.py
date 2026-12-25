from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy import text
from sqlalchemy.orm import Session


from app.api.routes.claim_routes import router as claim_router
from app.api.routes.chat_routes import router as chat_router
from app.database.connection import get_db


app = FastAPI(
    title="Enterprise Claims Agentic AI",
    version="1.0.0"
)


@app.get("/")
async def home():
    return {
        "application": "Enterprise Claims Agentic AI",
        "message": "Application is running"
    }


@app.get("/health")
async def health_check():
    return {
        "status": "UP",
        "service": "Claims AI Backend"
    }


@app.get("/health/db")
def database_health(db: Session = Depends(get_db)):
    try:
        result = db.execute(
            text("""
                SELECT current_database(), current_timestamp
            """)
        )

        row = result.fetchone()

        if row is None:
            raise HTTPException(
                status_code=503,
                detail="Database query returned no results"
            )

        return {
            "status": "CONNECTED",
            "database": row[0],
            "database_time": str(row[1])
        }

    except HTTPException:
        raise

    except Exception as exception:
        raise HTTPException(
            status_code=503,
            detail=f"Database connection failed: {str(exception)}"
        )


@app.get("/health/db/tables")
def get_database_tables(db: Session = Depends(get_db)):
    try:
        query = text("""
            SELECT table_name
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_type = 'BASE TABLE'
            ORDER BY table_name
        """)

        result = db.execute(query)

        tables = [row[0] for row in result.fetchall()]

        return {
            "database": "agentic_ai_db",
            "total_tables": len(tables),
            "tables": tables
        }

    except Exception as exception:
        raise HTTPException(
            status_code=500,
            detail=str(exception)
        )


# Existing claim routes - preserved
app.include_router(claim_router)
app.include_router(chat_router)