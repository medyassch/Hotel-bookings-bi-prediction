"""Charge le CSV dans SQLite et crée le schéma en étoile."""
import sqlite3
from pathlib import Path

import pandas as pd

ROOT = Path(__file__).resolve().parent / "Hotel_Bi_Project"

with sqlite3.connect(ROOT / "Data" / "hotel.db") as con:
    pd.read_csv(ROOT / "Data" / "hotel_bookings.csv").to_sql(
        "stg_bookings", con, if_exists="replace", index=False
    )
    con.executescript((ROOT / "SQL" / "01_schema.sql").read_text(encoding="utf-8"))
    print(pd.read_sql("SELECT COUNT(*) AS lignes FROM FactBookings", con))
