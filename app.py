import streamlit as st
import pandas as pd
from sqlalchemy import create_engine
import plotly.express as px

# ✅ Adjust credentials & port if needed
DB_USER = "root"
DB_PASS = "Tharun123"    # your real password
DB_HOST = "localhost"
DB_PORT = "3306"
DB_NAME = "healthcare_db"

engine = create_engine(
    "mysql+mysqlconnector://root:Tharun123@localhost:3306/healthcare_db"
)


def run_query(query):
    with engine.connect() as conn:
        return pd.read_sql(query, conn)

st.set_page_config(page_title="🏥 Healthcare Dashboard", layout="wide")

st.title("🏥 Healthcare Database Explorer")


query_options = {
    "Total Billing per Patient": """
        SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
               SUM(b.total_amount) AS total_billed
        FROM patients p
        JOIN visits v ON p.patient_id = v.patient_id
        JOIN billing b ON v.visit_id = b.visit_id
        GROUP BY patient_name
        ORDER BY total_billed DESC;
    """,
    "Top Doctors by Visits": """
        SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
               COUNT(v.visit_id) AS total_visits
        FROM doctors d
        JOIN visits v ON d.doctor_id = v.doctor_id
        GROUP BY doctor_name
        ORDER BY total_visits DESC;
    """,
    "Pending Payments": """
        SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient_name,
               b.total_amount
        FROM billing b
        JOIN visits v ON b.visit_id = v.visit_id
        JOIN patients p ON v.patient_id = p.patient_id
        WHERE b.payment_status = 'Pending';
    """,
    "Prescription Summary by Doctor": """
        SELECT CONCAT(d.first_name, ' ', d.last_name) AS doctor_name,
               COUNT(pr.prescription_id) AS total_prescriptions
        FROM doctors d
        JOIN visits v ON d.doctor_id = v.doctor_id
        JOIN prescriptions pr ON v.visit_id = pr.visit_id
        GROUP BY doctor_name
        ORDER BY total_prescriptions DESC;
    """,
    "Average Fee by Specialty": """
        SELECT d.specialty,
               AVG(v.consultation_fee) AS avg_fee
        FROM doctors d
        JOIN visits v ON d.doctor_id = v.doctor_id
        GROUP BY d.specialty
        ORDER BY avg_fee DESC;
    """
}

selected_query = st.selectbox("📌 Choose a query to run", list(query_options.keys()))

if st.button("Run Query"):
    query = query_options[selected_query]
    df = run_query(query)
    st.subheader(f"Results: {selected_query}")
    st.dataframe(df)

    # Optional: quick visualization if numeric columns exist
    if df.shape[1] == 2 and pd.api.types.is_numeric_dtype(df[df.columns[1]]):
        fig = px.bar(df, x=df.columns[0], y=df.columns[1], title=selected_query)
        st.plotly_chart(fig, use_container_width=True)
