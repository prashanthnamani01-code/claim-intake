
import streamlit as st

from frontend.services.api_client import (
    check_backend_health,
    check_database_health
)

from frontend.components.sidebar import render_sidebar

from frontend.components.chat_interface import (
    render_chat_interface
)

from frontend.components.claim_context import (
    render_claim_context
)


# -------------------------------------------------
# PAGE CONFIGURATION
# -------------------------------------------------

st.set_page_config(
    page_title="Enterprise Claims AI",
    page_icon="🚗",
    layout="wide",
    initial_sidebar_state="expanded"
)


# -------------------------------------------------
# CUSTOM CSS
# -------------------------------------------------



st.markdown("""
<style>
/* ==============================
   GLOBAL THEME
============================== */

.stApp {
    background: #F5F7FB;
    color: #263449;
    font-family: "Inter", "Segoe UI", sans-serif;
}

.block-container {
    max-width: 1500px;
    padding: 2rem 2.5rem 2rem 2.5rem;
}

/* ==============================
   SIDEBAR
============================== */

[data-testid="stSidebar"] {
    background: #FFFFFF;
    border-right: 1px solid #E8EDF4;
}

[data-testid="stSidebar"] > div {
    padding: 1.5rem 1rem;
}

[data-testid="stSidebar"] h2 {
    color: #172B4D !important;
    font-size: 24px;
    font-weight: 700;
}

[data-testid="stSidebar"] p {
    color: #8492A6 !important;
    font-size: 13px;
}

/* Sidebar navigation */
[data-testid="stSidebar"] [role="radiogroup"] {
    gap: 7px;
}

[data-testid="stSidebar"] [role="radiogroup"] label {
    background: transparent;
    border-radius: 8px;
    padding: 10px 12px;
    color: #526176 !important;
    transition: background 0.2s ease;
}

[data-testid="stSidebar"] [role="radiogroup"] label:hover {
    background: #F1F5FB;
}

/* ==============================
   HEADINGS AND TEXT
============================== */

h1, h2, h3, h4 {
    color: #172B4D !important;
    font-weight: 650 !important;
    letter-spacing: -0.4px;
}

p, label {
    color: #526176;
}

[data-testid="stCaptionContainer"] {
    color: #8492A6 !important;
    font-size: 13px;
}

/* ==============================
   CHAT AREA
============================== */

[data-testid="stChatMessage"] {
    background: #FFFFFF;
    border: 1px solid #E8EDF4;
    border-radius: 12px;
    padding: 16px;
    margin-bottom: 12px;
    box-shadow: 0 2px 6px rgba(20, 40, 70, 0.025);
}

[data-testid="stChatMessage"] p {
    color: #34445B;
    line-height: 1.65;
    font-size: 14px;
}

/* Chat input */
[data-testid="stChatInput"] {
    background: #FFFFFF;
    border: 1px solid #DCE4EF;
    border-radius: 12px;
    box-shadow: 0 3px 12px rgba(20, 40, 70, 0.04);
}

[data-testid="stChatInput"]:focus-within {
    border-color: #4F7FE8;
    box-shadow: 0 0 0 2px rgba(79, 127, 232, 0.12);
}

[data-testid="stChatInput"] textarea {
    color: #263449 !important;
    background: #FFFFFF !important;
}

/* ==============================
   BUTTONS
============================== */

.stButton > button {
    background: #315FE8;
    color: #FFFFFF !important;
    border: 1px solid #315FE8;
    border-radius: 8px;
    padding: 8px 18px;
    font-weight: 600;
    transition: all 0.2s ease;
}

.stButton > button:hover {
    background: #244CC5;
    border-color: #244CC5;
    color: #FFFFFF !important;
}

/* ==============================
   STATUS AND ALERTS
============================== */

[data-testid="stAlert"] {
    border-radius: 9px;
    border: 1px solid #E2E8F0;
}

/* ==============================
   DIVIDERS
============================== */

hr {
    border: none;
    border-top: 1px solid #E8EDF4;
    margin: 1rem 0;
}

/* ==============================
   SCROLLBAR
============================== */

::-webkit-scrollbar {
    width: 6px;
}

::-webkit-scrollbar-thumb {
    background: #C9D3E1;
    border-radius: 10px;
}

::-webkit-scrollbar-track {
    background: transparent;
}
</style>
""", unsafe_allow_html=True)



# -------------------------------------------------
# BACKEND HEALTH STATUS
# -------------------------------------------------

backend_result = check_backend_health()

database_result = check_database_health()

st.session_state.backend_status = backend_result.get(
    "status", "DOWN"
)

st.session_state.database_status = database_result.get(
    "status", "DOWN"
)


# -------------------------------------------------
# SIDEBAR
# -------------------------------------------------

selected_page = render_sidebar()


# -------------------------------------------------
# MAIN CONTENT
# -------------------------------------------------

if selected_page == "New Claim":

    st.markdown(
        '<div class="main-title">New Claim Intake</div>',
        unsafe_allow_html=True
    )

    st.markdown(
        '<div class="main-subtitle">'
        'Create and validate a new vehicle claim '
        'using the AI assistant.'
        '</div>',
        unsafe_allow_html=True
    )

    st.write("")

    chat_column, context_column = st.columns(
        [1.8, 1],
        gap="large"
    )

    with chat_column:

        render_chat_interface()

    with context_column:

        with st.container(border=True):

            render_claim_context()


elif selected_page == "Existing Claims":

    st.title("Existing Claims")

    st.info(
        "Claim search and retrieval will be implemented "
        "after the repository layer."
    )


elif selected_page == "Claim History":

    st.title("Claim History")

    st.info(
        "Claim history and audit information will be "
        "implemented in a later step."
    )


elif selected_page == "Dashboard":

    st.title("Claims Dashboard")

    st.info(
        "Claim metrics and analytics will be implemented "
        "after database repositories are ready."
    )


# -------------------------------------------------
# FOOTER
# -------------------------------------------------

st.divider()

st.caption(
    "Enterprise Claims Agentic AI | Development Version 1.0"
)
