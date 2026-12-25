
import streamlit as st

from frontend.services.api_client import send_chat_message


def initialize_chat():

    if "messages" not in st.session_state:
        st.session_state.messages = [
            {
                "role": "assistant",
                "content": (
                    "Welcome to Enterprise Claims AI. "
                    "I can help you with claim intake. "
                    "Would you like to create a new claim?"
                )
            }
        ]

    if "session_id" not in st.session_state:
        st.session_state.session_id = "session-001"

def render_chat_interface():

    initialize_chat()

    st.markdown("## Claims Assistant")

    st.caption(
        "AI-powered claim intake and management"
    )

    st.divider()

    # Display conversation history
    for message in st.session_state.messages:

        with st.chat_message(message["role"]):

            st.markdown(message["content"])

    # Chat input
    user_input = st.chat_input(
        "Ask something about claims..."
    )

    if user_input:

        st.session_state.messages.append(
            {
                "role": "user",
                "content": user_input
            }
        )

        with st.chat_message("user"):
            st.markdown(user_input)

        with st.chat_message("assistant"):

            with st.spinner("Connecting to Claims AI..."):

                result = send_chat_message(
                    message=user_input,
                    session_id=st.session_state.session_id
                )

                if result.get("status") == "ERROR":

                    assistant_response = (
                        "The chat API is not connected yet. "
                        "Your message was received by the UI, "
                        "but the backend chat endpoint is "
                        "the next integration step."
                    )

                else:

                    assistant_response = result.get(
                        "response",
                        "No response received from backend."
                    )

                st.markdown(assistant_response)

        st.session_state.messages.append(
            {
                "role": "assistant",
                "content": assistant_response
            }
        )