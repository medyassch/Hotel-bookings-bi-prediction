"""Prédit l'annulation (is_canceled). Découpage chronologique : 60 / 20 / 20."""
import sqlite3
from pathlib import Path

import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import HistGradientBoostingClassifier, RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import classification_report, roc_auc_score
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder, StandardScaler

ROOT = Path(__file__).resolve().parent / "Hotel_Bi_Project"

with sqlite3.connect(ROOT / "Data" / "hotel.db") as con:
    df = pd.read_sql("SELECT * FROM v_ml_bookings ORDER BY arrival_date", con)

X = df.drop(columns=["is_canceled", "arrival_date"])
y = df["is_canceled"]
cat = X.select_dtypes(include="object").columns.tolist()
num = [c for c in X.columns if c not in cat]

a, b = int(len(df) * 0.6), int(len(df) * 0.8)


def make(model):
    prep = ColumnTransformer(
        [
            ("cat", OneHotEncoder(handle_unknown="ignore", sparse_output=False), cat),
            ("num", StandardScaler(), num),
        ]
    )
    return Pipeline([("prep", prep), ("model", model)])


models = {
    "LogisticRegression": LogisticRegression(max_iter=2000),
    "RandomForest": RandomForestClassifier(
        n_estimators=150, min_samples_leaf=5, random_state=42, n_jobs=-1
    ),
    "GradientBoosting": HistGradientBoostingClassifier(random_state=42),
}

scores = {}
for name, model in models.items():
    pipe = make(model).fit(X[:a], y[:a])
    scores[name] = roc_auc_score(y[a:b], pipe.predict_proba(X[a:b])[:, 1])
    print(f"{name}: AUC validation = {scores[name]:.3f}")

best = max(scores, key=scores.get)
pipe = make(models[best]).fit(X[:b], y[:b])
proba = pipe.predict_proba(X[b:])[:, 1]
print(f"\nMeilleur : {best} | AUC test = {roc_auc_score(y[b:], proba):.3f}")
print(classification_report(y[b:], pipe.predict(X[b:]), digits=3))
print("Taux d'annulation du test :", round(y[b:].mean(), 3))

joblib.dump(
    {"pipeline": pipe, "defaults": X.mode().iloc[0].to_dict(),
     "choices": {c: sorted(X[c].unique()) for c in cat}, "columns": list(X.columns)},
    ROOT / "Models" / "model.pkl",
    compress=3,
)
