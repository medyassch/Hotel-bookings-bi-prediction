# 🏨 Hotel Bookings : BI et prédiction des annulations

1. **BI** : schéma en étoile SQL, requêtes d'analyse et dashboard Power BI.
2. **Prédiction** : probabilité qu'une réservation soit annulée (`is_canceled`), avec une application Streamlit.

## Architecture

```mermaid
flowchart LR
    CSV[(CSV)] --> DB[(SQLite<br>schéma en étoile)]
    DB --> Q[02_analysis.sql<br>KPIs]
    DB --> V[v_ml_bookings] --> TR[train.py] --> M[[model.pkl]] --> APP[app.py]
    CSV -.-> PBI[Dashboard Power BI]
```

`FactBookings` est reliée à `DimDate`, `DimHotel`, `DimMarket` et `DimCustomer`.

## Structure

```
Hotel_Bi_Project/
    Data/        hotel_bookings.csv (hotel.db est généré)
    SQL/         01_schema.sql, 02_analysis.sql
    Dashboard/   Hotel_Dashboard.pbix
    src/         build_database.py, train.py
    Models/      model.pkl
    app.py
    requirements.txt
    README.md
    .gitignore
README.md
app.py
build_database.py
train.py
```

## Installation et utilisation

Python 3.10 à 3.13.

```bash
cd Hotel_Bi_Project
pip install -r requirements.txt
python src/build_database.py
python src/train.py
streamlit run app.py
```

## Modèle

Le découpage est chronologique (60 % entraînement, 20 % validation, 20 % test). Le modèle retenu en validation est le Gradient Boosting.

| Mesure sur le test | Score |
|---|---|
| AUC | 0,771 |
| Accuracy | 0,729 (toujours « non annulée » : 0,654) |
| Précision (annulée) | 0,682 |
| Rappel (annulée) | 0,406 |

Variables exclues, car connues ou modifiées après la réservation : `reservation_status`, `reservation_status_date`, `assigned_room_type`, `booking_changes`, `days_in_waiting_list`, `required_car_parking_spaces`, `country`.

## Données

*Hotel Booking Demand* (Antonio, Almeida et Nunes, 2019). La base SQL supprime les doublons exacts (87 396 lignes sur 119 390).
