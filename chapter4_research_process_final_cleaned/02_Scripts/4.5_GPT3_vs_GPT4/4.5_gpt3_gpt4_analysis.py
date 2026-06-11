import pandas as pd
from pathlib import Path

folder = Path(__file__).parent
file_path = folder / "cleaned_ai_detector_data.csv"

df = pd.read_csv(file_path)

df["actual_label"] = df["actual_label"].astype(str).str.strip()
df["predicted_label"] = df["predicted_label"].astype(str).str.strip()
df["text_model"] = df["text_model"].astype(str).str.strip()
df["ai_confidence_score"] = pd.to_numeric(df["ai_confidence_score"], errors="coerce")

df_ai = df[df["text_model"].isin(["GPT3", "GPT4"])].copy()

df_ai["correct"] = df_ai["actual_label"] == df_ai["predicted_label"]

summary = (
    df_ai
    .groupby("text_model")
    .agg(
        Total=("correct", "count"),
        Correct=("correct", "sum"),
        Mean_Confidence=("ai_confidence_score", "mean"),
        Median_Confidence=("ai_confidence_score", "median"),
        Minimum_Confidence=("ai_confidence_score", "min"),
        Maximum_Confidence=("ai_confidence_score", "max")
    )
    .reset_index()
)

summary["Accuracy"] = summary["Correct"] / summary["Total"]
summary["Accuracy (%)"] = summary["Accuracy"] * 100
summary["Mean Confidence (%)"] = summary["Mean_Confidence"] * 100

summary = summary.round({
    "Accuracy": 4,
    "Accuracy (%)": 2,
    "Mean_Confidence": 4,
    "Mean Confidence (%)": 2,
    "Median_Confidence": 4,
    "Minimum_Confidence": 4,
    "Maximum_Confidence": 4
})

r_ready = summary.melt(
    id_vars=["text_model"],
    value_vars=[
        "Accuracy (%)",
        "Mean Confidence (%)"
    ],
    var_name="Metric",
    value_name="Percentage"
)

r_ready["Metric"] = r_ready["Metric"].replace({
    "Accuracy (%)": "Accuracy",
    "Mean Confidence (%)": "Mean AI Confidence Score"
})

summary_output = folder / "chapter4_4_5_gpt3_gpt4_summary.csv"
r_ready_output = folder / "chapter4_4_5_gpt3_gpt4_R_ready.csv"

summary.to_csv(summary_output, index=False)
r_ready.to_csv(r_ready_output, index=False)

print("CSV files created successfully:")
print(summary_output)
print(r_ready_output)