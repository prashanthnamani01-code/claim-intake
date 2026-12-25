from fastapi import APIRouter

from app.schemas.claim_schema import (
    ClaimIntakeRequest,
    ClaimIntakeResponse
)

from app.services.claim_service import ClaimService


router = APIRouter(
    prefix="/api/v1/claims",
    tags=["Claims"]
)


@router.post("/intake",response_model=ClaimIntakeResponse)
async def intake_claim(request: ClaimIntakeRequest):

    return ClaimService.intake_claim(request)