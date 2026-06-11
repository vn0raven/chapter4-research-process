import pandas as pd
from pathlib import Path

folder = Path(__file__).parent
file_path = folder / "cleaned_ai_detector_data.csv"

df = pd.read_csv(file_path)

df["actual_label"] = df["actual_label"].astype(str).str.strip()
df["predicted_label"] = df["predicted_label"].astype(str).str.strip()
df["ai_confidence_score"] = pd.to_numeric(df["ai_confidence_score"], errors="coerce")

df["correct"] = df["actual_label"] == df["predicted_label"]

df["correct_status"] = df["correct"].map({
    True: "Correct",
    False: "Incorrect"
})

r_ready = df[
    [
        "correct_status",
        "ai_confidence_score"
    ]
].dropna()

summary = (
    r_ready
    .groupby("correct_status")["ai_confidence_score"]
    .agg(
        Count="count",
        Mean="mean",
        Median="median",
        Standard_Deviation="std",
        Minimum="min",
        Q1=lambda x: x.quantile(0.25),
        Q3=lambda x: x.quantile(0.75),
        Maximum="max"
    )
    .reset_index()
)

summary = summary.round({
    "Mean": 4,
    "Median": 4,
    "Standard_Deviation": 4,
    "Minimum": 4,
    "Q1": 4,
    "Q3": 4,
    "Maximum": 4
})

r_ready_output = folder / "chapter4_4_3_confidence_by_correctness_R_ready.csv"
summary_output = folder / "chapter4_4_3_confidence_by_correctness_summary.csv"

r_ready.to_csv(r_ready_output, index=False)
summary.to_csv(summary_output, index=False)

print("CSV files created successfully:")
print(r_ready_output)
print(summary_output)