from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.config import settings


# Create database engine
engine = create_engine(
    settings.DATABASE_URL,

    pool_size=settings.DATABASE_POOL_SIZE,

    max_overflow=settings.DATABASE_MAX_OVERFLOW,

    pool_pre_ping=True,

    echo=settings.DEBUG
)


# Create database session factory
SessionLocal = sessionmaker(
    bind=engine,

    autocommit=False,

    autoflush=False,

    expire_on_commit=False
)


# Dependency for FastAPI endpoints
def get_db():

    db = SessionLocal()

    try:

        yield db

    finally:

        db.close()