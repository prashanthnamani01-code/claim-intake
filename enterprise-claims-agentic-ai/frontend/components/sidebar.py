
import streamlit as st


def render_sidebar():

    with st.sidebar:

        st.markdown(
            """
            <div style="padding: 12px 0 20px 0;">
                <h2 style="margin-bottom:0;">Claims AI</h2>
                <p style="color:#9CA3AF;font-size:13px;">
                    Enterprise Claims Management
                </p>
            </div>
            """,
            unsafe_allow_html=True
        )

        st.divider()

        st.markdown("### Workspace")

        selected_page = st.radio(
            "Navigation",
            [
                "New Claim",
                "Existing Claims",
                "Claim History",
                "Dashboard"
            ],
            label_visibility="collapsed"
        )

        st.divider()

        st.markdown("### System Status")

        backend = st.session_state.get(
            "backend_status", "UNKNOWN"
        )

        database = st.session_state.get(
            "database_status", "UNKNOWN"
        )

        if backend == "UP":
            st.success("Backend: Connected")
        else:
            st.error("Backend: Disconnected")

        if database == "CONNECTED":
            st.success("Database: Connected")
        else:
            st.error("Database: Disconnected")

        st.divider()

        st.caption("Enterprise Claims Agentic AI")
        st.caption("Development Environment")

        return selected_page
