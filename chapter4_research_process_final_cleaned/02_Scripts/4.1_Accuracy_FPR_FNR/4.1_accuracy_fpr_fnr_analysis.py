import pandas as pd


# ==============================
# 1. LOAD CLEANED DATASET
# ==============================

file_path = "cleaned_ai_detector_data.csv"
df = pd.read_csv(file_path)

# Clean text values
df["actual_label"] = df["actual_label"].astype(str).str.strip()
df["predicted_label"] = df["predicted_label"].astype(str).str.strip()
df["detector_name"] = df["detector_name"].astype(str).str.strip()


# ==============================
# 2. CREATE ERROR TYPE COLUMN
# ==============================

def classify_error(row):
    if row["actual_label"] == "AI" and row["predicted_label"] == "AI":
        return "TP"
    elif row["actual_label"] == "Human" and row["predicted_label"] == "Human":
        return "TN"
    elif row["actual_label"] == "Human" and row["predicted_label"] == "AI":
        return "FP"
    elif row["actual_label"] == "AI" and row["predicted_label"] == "Human":
        return "FN"
    else:
        return "Unclassified"

df["error_type"] = df.apply(classify_error, axis=1)


# ==============================
# 3. COUNT TP, TN, FP, FN BY DETECTOR
# ==============================

summary = (
    df.groupby(["detector_name", "error_type"])
    .size()
    .unstack(fill_value=0)
    .reset_index()
)

# Make sure all columns exist
for col in ["TP", "TN", "FP", "FN"]:
    if col not in summary.columns:
        summary[col] = 0

# Total predictions
summary["Total"] = summary["TP"] + summary["TN"] + summary["FP"] + summary["FN"]


# ==============================
# 4. COMPUTE ACCURACY, FPR, FNR
# ==============================

summary["Accuracy"] = (summary["TP"] + summary["TN"]) / summary["Total"]

summary["False Positive Rate"] = summary["FP"] / (summary["FP"] + summary["TN"])

summary["False Negative Rate"] = summary["FN"] / (summary["FN"] + summary["TP"])

# Percentage columns
summary["Accuracy (%)"] = summary["Accuracy"] * 100
summary["False Positive Rate (%)"] = summary["False Positive Rate"] * 100
summary["False Negative Rate (%)"] = summary["False Negative Rate"] * 100

# Round for readable output
summary = summary.round({
    "Accuracy": 4,
    "False Positive Rate": 4,
    "False Negative Rate": 4,
    "Accuracy (%)": 2,
    "False Positive Rate (%)": 2,
    "False Negative Rate (%)": 2
})


# ==============================
# 5. CREATE TABLE FOR R VISUALIZATION
# ==============================

r_ready = summary.melt(
    id_vars=["detector_name"],
    value_vars=[
        "Accuracy (%)",
        "False Positive Rate (%)",
        "False Negative Rate (%)"
    ],
    var_name="Metric",
    value_name="Percentage"
)

# Shorten metric names for charts
r_ready["Metric"] = r_ready["Metric"].replace({
    "Accuracy (%)": "Accuracy",
    "False Positive Rate (%)": "FPR",
    "False Negative Rate (%)": "FNR"
})


# ==============================
# 6. EXPORT TO CSV
# ==============================

summary_output = "chapter4_4_1_accuracy_fpr_fnr_by_detector_summary.csv"
r_ready_output = "chapter4_4_1_accuracy_fpr_fnr_by_detector_R_ready.csv"

summary.to_csv(summary_output, index=False)
r_ready.to_csv(r_ready_output, index=False)

print("CSV files created successfully:")
print(summary_output)
print(r_ready_output)