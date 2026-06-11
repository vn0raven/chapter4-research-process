import pandas as pd
from pathlib import Path

folder = Path(__file__).parent
file_path = folder / "cleaned_ai_detector_data.csv"

df = pd.read_csv(file_path)

df["actual_label"] = df["actual_label"].astype(str).str.strip()
df["predicted_label"] = df["predicted_label"].astype(str).str.strip()
df["native_speaker_status"] = df["native_speaker_status"].astype(str).str.strip()

human_df = df[df["actual_label"] == "Human"].copy()

human_df = human_df[
    human_df["native_speaker_status"].isin(["Yes", "No"])
].copy()

human_df["false_positive"] = human_df["predicted_label"] == "AI"
human_df["true_negative"] = human_df["predicted_label"] == "Human"

summary = (
    human_df
    .groupby("native_speaker_status")
    .agg(
        Total_Human_Texts=("actual_label", "count"),
        False_Positives=("false_positive", "sum"),
        True_Negatives=("true_negative", "sum")
    )
    .reset_index()
)

summary["False Positive Rate"] = (
    summary["False_Positives"] /
    (summary["False_Positives"] + summary["True_Negatives"])
)

summary["False Positive Rate (%)"] = summary["False Positive Rate"] * 100

summary["Native Speaker Status"] = summary["native_speaker_status"].replace({
    "Yes": "Native English Writer",
    "No": "Non-Native English Writer"
})

summary = summary.round({
    "False Positive Rate": 4,
    "False Positive Rate (%)": 2
})

r_ready = summary[
    [
        "Native Speaker Status",
        "False Positive Rate (%)",
        "False_Positives",
        "True_Negatives",
        "Total_Human_Texts"
    ]
].copy()

summary_output = folder / "chapter4_4_6_native_status_fpr_summary.csv"
r_ready_output = folder / "chapter4_4_6_native_status_fpr_R_ready.csv"

summary.to_csv(summary_output, index=False)
r_ready.to_csv(r_ready_output, index=False)

print("CSV files created successfully:")
print(summary_output)
print(r_ready_output)