
import os

import requests


API_BASE_URL = os.getenv(
    "API_BASE_URL",
    "http://127.0.0.1:8000"
)


def check_backend_health():

    try:
        response = requests.get(
            f"{API_BASE_URL}/health",
            timeout=5
        )

        response.raise_for_status()

        return response.json()

    except requests.RequestException as exception:

        return {
            "status": "DOWN",
            "error": str(exception)
        }


def check_database_health():

    try:
        response = requests.get(
            f"{API_BASE_URL}/health/db",
            timeout=5
        )

        response.raise_for_status()

        return response.json()

    except requests.RequestException as exception:

        return {
            "status": "DOWN",
            "error": str(exception)
        }


def send_chat_message(message: str, session_id: str):

    try:
        response = requests.post(
            f"{API_BASE_URL}/api/v1/chat",
            json={
                "message": message,
                "session_id": session_id
            },
            timeout=60
        )

        response.raise_for_status()

        return response.json()

    except requests.RequestException as exception:

        return {
            "status": "ERROR",
            "message": str(exception)
        }
