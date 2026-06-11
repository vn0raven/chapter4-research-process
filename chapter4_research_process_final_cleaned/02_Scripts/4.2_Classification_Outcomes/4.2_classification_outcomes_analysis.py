import pandas as pd
from pathlib import Path

folder = Path(__file__).parent
file_path = folder / "cleaned_ai_detector_data.csv"

df = pd.read_csv(file_path)

df["actual_label"] = df["actual_label"].astype(str).str.strip()
df["predicted_label"] = df["predicted_label"].astype(str).str.strip()
df["detector_name"] = df["detector_name"].astype(str).str.strip()

def classify_error(row):
    actual = row["actual_label"]
    predicted = row["predicted_label"]

    if actual == "AI" and predicted == "AI":
        return "TP"
    if actual == "Human" and predicted == "Human":
        return "TN"
    if actual == "Human" and predicted == "AI":
        return "FP"
    if actual == "AI" and predicted == "Human":
        return "FN"
    return "Unclassified"

df["error_type"] = df.apply(classify_error, axis=1)

summary = (
    df.groupby(["detector_name", "error_type"])
    .size()
    .reset_index(name="Count")
)

total_by_detector = (
    df.groupby("detector_name")
    .size()
    .reset_index(name="Total")
)

summary = summary.merge(total_by_detector, on="detector_name", how="left")
summary["Percentage"] = (summary["Count"] / summary["Total"]) * 100
summary["Percentage"] = summary["Percentage"].round(2)

error_order = ["TP", "TN", "FP", "FN"]

summary["error_type"] = pd.Categorical(
    summary["error_type"],
    categories=error_order,
    ordered=True
)

summary = summary.sort_values(["detector_name", "error_type"])

wide_summary = (
    summary.pivot_table(
        index="detector_name",
        columns="error_type",
        values="Count",
        aggfunc="sum",
        fill_value=0,
        observed=False
    )
    .reset_index()
)

for col in ["TP", "TN", "FP", "FN"]:
    if col not in wide_summary.columns:
        wide_summary[col] = 0

wide_summary["Total"] = (
    wide_summary["TP"] +
    wide_summary["TN"] +
    wide_summary["FP"] +
    wide_summary["FN"]
)

summary_output = folder / "chapter4_4_2_error_type_by_detector_R_ready.csv"
wide_output = folder / "chapter4_4_2_error_type_by_detector_summary.csv"

summary.to_csv(summary_output, index=False)
wide_summary.to_csv(wide_output, index=False)

print("CSV files created successfully:")
print(summary_output)
print(wide_output)