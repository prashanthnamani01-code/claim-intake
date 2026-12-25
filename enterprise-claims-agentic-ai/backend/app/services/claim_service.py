from uuid import uuid4

from app.schemas.claim_schema import (
    ClaimIntakeRequest,
    ClaimIntakeResponse
)


class ClaimService:

    @staticmethod
    def intake_claim(
        request: ClaimIntakeRequest
    ) -> ClaimIntakeResponse:

        # Temporary mock implementation.
        # Database and duplicate validation will be added next.

        claim_id = f"CLM-{uuid4().hex[:8].upper()}"

        return ClaimIntakeResponse(
            status="SUCCESS",
            message="Claim intake submitted successfully",
            claim_id=claim_id,
            vin=request.vin,
            ra_number=request.ra_number,
            date_of_loss=request.date_of_loss
        )