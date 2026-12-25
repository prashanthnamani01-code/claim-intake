
import streamlit as st


def render_claim_context():

    st.markdown("### Claim Information")

    st.caption("Information collected during intake")

    st.divider()

    claim_details = st.session_state.get(
        "claim_details",
        {}
    )

    fields = {
        "VIN": "vin",
        "Rental Agreement": "ra_number",
        "Date of Loss": "date_of_loss",
        "Claim ID": "claim_id"
    }

    for label, key in fields.items():

        value = claim_details.get(key, "Not provided")

        st.markdown(f"**{label}**")

        st.text(str(value))

        st.divider()

    st.markdown("### Validation Status")

    validation = st.session_state.get(
        "validation_status",
        {}
    )

    if not validation:

        st.info("Waiting for claim validation")

    else:

        for name, passed in validation.items():

            if passed:
                st.success(f"{name}: Passed")
            else:
                st.error(f"{name}: Failed")
