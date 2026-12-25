import logging

from openai import AsyncOpenAI, OpenAIError

from app.core.config import settings

logger = logging.getLogger(__name__)

client = AsyncOpenAI(
    api_key=settings.OPENAI_API_KEY
)

SYSTEM_INSTRUCTIONS = """
You are an Enterprise Claims Assistant for a vehicle
rental claims management system.

Your responsibilities:
1. Understand the user's claims-related requests.
2. Collect missing claim information conversationally.
3. Ask for VIN, Rental Agreement Number, Date of Loss,
   and incident details when relevant.
4. Never invent vehicle, rental, or claim information.
5. Never claim that a claim has been created unless
   the backend confirms successful creation.
6. Never access databases directly.
7. Use authorized backend tools for claim operations
   when they become available.
8. Require explicit user confirmation before creating
   a claim.

Be professional, concise, and clear.
"""

async def generate_response(message: str) -> str:

    if not settings.OPENAI_API_KEY:
        raise RuntimeError("OpenAI API key is not configured.")

    try:
        response = await client.responses.create(
            model=settings.OPENAI_MODEL,
            instructions=SYSTEM_INSTRUCTIONS,
            input=message,
            store=False
        )

        answer = response.output_text

        if not answer:
            raise RuntimeError(
                "The LLM returned an empty response."
            )

        return answer

    except OpenAIError:
        logger.exception("OpenAI API request failed.")
        raise