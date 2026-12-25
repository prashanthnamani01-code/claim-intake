from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from app.services.llm_service import generate_response

router = APIRouter(
    prefix="/api/v1",
    tags=["Chat"]
)

class ChatRequest(BaseModel):
    message: str = Field(min_length=1)
    session_id: str


class ChatResponse(BaseModel):
    status: str
    response: str
    session_id: str


@router.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):

    message = request.message.strip()
    if not message:
        raise HTTPException(
            status_code=400,
            detail="Message cannot be empty"
        )

    # Temporary backend integration test.
    # OpenAI agent integration will replace this later.
    response = await generate_response(message)
    """ (
        f"Claims Assistant received your message: {message}. "
        "The backend chat endpoint is working. "
        "AI agent integration is the next step."
    ) """

    return ChatResponse(
        status="SUCCESS",
        response=response,
        session_id=request.session_id
    )
