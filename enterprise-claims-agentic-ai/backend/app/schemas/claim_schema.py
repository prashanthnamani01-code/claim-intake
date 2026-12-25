from datetime import date
from pydantic import BaseModel, Field


class ClaimIntakeRequest(BaseModel):
    vin: str = Field(min_length=17, max_length=17)
    ra_number: str = Field(min_length=1)
    date_of_loss: date


class ClaimIntakeResponse(BaseModel):
    status: str
    message: str
    claim_id: str | None = None
    vin: str
    ra_number: str
    date_of_loss: date