# 🏥 Healthcare DB + Streamlit (MySQL)

## Contents
- `healthcare_db.sql` → MySQL schema + data + queries 
- `app.py` → Streamlit dashboard (frontend) connected to MySQL
- Credentials used: user `root`, password `Tharun123`, DB `healthcare_db`, host `localhost`, port `3306`

## Setup

### 1) Import Database
1. Open **MySQL Workbench** → New Query tab.
2. Open `healthcare_db.sql` and **Run**.
3. You should see tables: `patients`, `doctors`, `visits`, `prescriptions`, `billing`.

### 2) Python Environment
```bash
pip install streamlit mysql-connector-python sqlalchemy pandas plotly
```
(Use your project venv or conda env.)

### 3) Run the Frontend
```bash
streamlit run app.py
```