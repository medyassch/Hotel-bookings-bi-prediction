"""Application Streamlit : risque d'annulation d'une réservation."""
from pathlib import Path

import joblib
import pandas as pd
import streamlit as st

st.set_page_config(page_title="Risque d'annulation", page_icon="🏨", layout="wide")


@st.cache_resource
def load():
    return joblib.load(Path(__file__).resolve().parent / "Hotel_Bi_Project" / "Models" / "model.pkl")


bundle = load()
st.title("🏨 Risque d'annulation d'une réservation")

values = {}
with st.form("booking"):
    cols = st.columns(3)
    for i, name in enumerate(bundle["columns"]):
        default = bundle["defaults"][name]
        with cols[i % 3]:
            if name in bundle["choices"]:
                options = bundle["choices"][name]
                values[name] = st.selectbox(name, options, index=options.index(default))
            else:
                values[name] = st.number_input(name, value=float(default))
    submit = st.form_submit_button("Prédire", type="primary")

if submit:
    p = bundle["pipeline"].predict_proba(pd.DataFrame([values]))[0, 1]
    st.metric("Probabilité d'annulation", f"{p:.0%}")
    st.progress(float(p))
