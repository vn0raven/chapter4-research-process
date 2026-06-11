# Chapter 4 Research Process: AI Detector Performance Analysis

This package contains the cleaned data, analysis scripts, processed visualization data, final figures, statistical outputs, and final process write-up for Chapter 4. The workflow analyzes how multiple AI text detectors classified human-written and AI-generated texts, with attention to accuracy, error types, confidence scores, AI model differences, native-speaker status, and inferential statistical testing.

## Package contents

```text
chapter4_research_process_final_cleaned/
├── 01_Final_Output/
│   ├── chapter4_data_process_writeup.docx
│   └── chapter4_data_process_writeup.md
├── 02_Scripts/
│   ├── 00_Writeup_Generation/
│   ├── 4.1_Accuracy_FPR_FNR/
│   ├── 4.2_Classification_Outcomes/
│   ├── 4.3_Confidence_By_Correctness/
│   ├── 4.4_Confidence_By_Detector/
│   ├── 4.5_GPT3_vs_GPT4/
│   ├── 4.6_Native_Status_FPR/
│   └── 4.7_Inferential_Statistics/
├── 03_Data_Cleaning/
├── 04_Processed_Data_For_Visualization/
├── 05_Data_Visualization_Final_Figures/
├── 06_Data_Analysis_Outputs/
└── 07_Cleanup_Manifests/
```

## Folder guide

| Folder | Purpose |
|---|---|
| `01_Final_Output/` | Final Chapter 4 process write-up in DOCX and Markdown format. |
| `02_Scripts/` | Python and R scripts used for the Chapter 4 analyses, visualizations, inferential statistics, and write-up generation. |
| `03_Data_Cleaning/` | Primary cleaned dataset and generated data dictionary. |
| `04_Processed_Data_For_Visualization/` | Analysis-ready CSV files used as inputs for the R visualization scripts. |
| `05_Data_Visualization_Final_Figures/` | Final selected PNG figures for Chapter 4. |
| `06_Data_Analysis_Outputs/` | Summary statistics, inferential test outputs, logistic regression outputs, and copy-ready tables. |
| `07_Cleanup_Manifests/` | Cleanup summary, included-file manifest, original source inventory, and removed duplicate/draft manifest. |

## Dataset

The primary dataset is:

```text
03_Data_Cleaning/cleaned_ai_detector_data.csv
```

The cleaned dataset contains **6,150 rows** and **11 columns**.

| Column | Description |
|---|---|
| `actual_label` | Ground-truth label for the text, such as `Human` or `AI`. |
| `ai_confidence_score` | Detector confidence score for AI classification. |
| `predicted_label` | Detector-predicted label. |
| `detector_name` | AI detector used for the classification. |
| `native_speaker_status` | Native-speaker status associated with human-authored texts. |
| `text_type` | Source or type of text. |
| `text_model` | Text model/category, including `Human`, `GPT3`, and `GPT4`. |
| `document_id` | Document identifier. |
| `prompt_type` | Prompt category used for AI-generated text, where applicable. |
| `correct` | Boolean indicator showing whether the predicted label matched the actual label. |
| `error_type` | Classification outcome: `TP`, `TN`, `FP`, or `FN`. |

A generated data dictionary is also available at:

```text
03_Data_Cleaning/cleaned_dataset_data_dictionary.csv
```

## Analysis workflow

The Chapter 4 workflow is organized into seven analysis sections.

### 4.1 Accuracy, false positive rate, and false negative rate

Compares each detector using accuracy, false positive rate, and false negative rate.

Key outputs:

- `04_Processed_Data_For_Visualization/4.1_accuracy_fpr_fnr_R_ready.csv`
- `06_Data_Analysis_Outputs/4.1_accuracy_fpr_fnr_summary.csv`
- `05_Data_Visualization_Final_Figures/4.1_accuracy_fpr_fnr_by_detector_final.png`

### 4.2 Classification outcomes by detector

Summarizes true positives, true negatives, false positives, and false negatives by detector.

Key outputs:

- `04_Processed_Data_For_Visualization/4.2_error_type_by_detector_R_ready.csv`
- `06_Data_Analysis_Outputs/4.2_error_type_by_detector_summary.csv`
- `05_Data_Visualization_Final_Figures/4.2_classification_outcomes_by_detector_final.png`

### 4.3 Confidence by correctness

Compares detector confidence scores for correct and incorrect classifications.

Key outputs:

- `04_Processed_Data_For_Visualization/4.3_confidence_by_correctness_R_ready.csv`
- `06_Data_Analysis_Outputs/4.3_confidence_by_correctness_summary.csv`
- `05_Data_Visualization_Final_Figures/4.3_confidence_by_correctness_actual_label_final.png`

### 4.4 Confidence by detector

Compares confidence-score distributions across detectors.

Key outputs:

- `04_Processed_Data_For_Visualization/4.4_confidence_by_detector_R_ready.csv`
- `06_Data_Analysis_Outputs/4.4_confidence_by_detector_summary.csv`
- `05_Data_Visualization_Final_Figures/4.4_confidence_by_detector_final.png`

### 4.5 GPT-3 vs GPT-4 comparison

Compares detector accuracy and mean confidence scores for GPT-3-generated and GPT-4-generated texts.

Key outputs:

- `04_Processed_Data_For_Visualization/4.5_gpt3_gpt4_R_ready.csv`
- `06_Data_Analysis_Outputs/4.5_gpt3_gpt4_summary.csv`
- `05_Data_Visualization_Final_Figures/4.5_gpt3_vs_gpt4_accuracy_confidence_final.png`

### 4.6 Native-speaker status and false positives

Compares false positive rates for human-authored texts by native-speaker status.

Key outputs:

- `04_Processed_Data_For_Visualization/4.6_native_status_fpr_R_ready.csv`
- `06_Data_Analysis_Outputs/4.6_native_status_fpr_summary.csv`
- `05_Data_Visualization_Final_Figures/4.6_native_vs_non_native_false_positive_rate_final.png`

### 4.7 Inferential statistics

Includes chi-square tests, t-tests, ANOVA, Tukey HSD post-hoc comparisons, logistic regression results, and logistic-regression visualizations.

Key outputs:

- `06_Data_Analysis_Outputs/4.7_Inferential_Statistics/chapter4_4_7_inferential_results_summary.csv`
- `06_Data_Analysis_Outputs/4.7_Inferential_Statistics/chapter4_4_7_logistic_regression_results.csv`
- `06_Data_Analysis_Outputs/4.7_Inferential_Statistics/chapter4_inferential_tables_copy_ready.txt`
- `05_Data_Visualization_Final_Figures/4.7_logistic_predicted_probability_by_text_model.png`
- `05_Data_Visualization_Final_Figures/4.7_logistic_regression_odds_ratio_plot.png`

## Main results summary

Selected descriptive results from the included output files:

- Detector accuracy ranged from **48.00%** to **59.35%** across the seven detectors.
- `OriginalityAI` had the highest detector-level accuracy in the included summary output at **59.35%**.
- `ZeroGPT` had the lowest false positive rate among the detector-level summaries at **11.70%**.
- GPT-3 texts had higher observed detector accuracy than GPT-4 texts in the included GPT comparison summary: **42.43%** vs. **24.47%**.
- Non-native English writer human texts had a higher false positive rate than native English writer human texts in the included native-speaker-status summary: **61.59%** vs. **3.22%**.
- Inferential outputs report statistically significant associations for detector type and correctness, detector type and error type, native-speaker status and predicted label, and AI model type and correctness.

## Requirements

The scripts use Python and R.

Python packages:

- `pandas`
- `python-docx` for the write-up generation script
- `rarfile` for the write-up generation script that references the original RAR archive

R packages:

- `ggplot2`

Base R functions are used for the inferential statistics script, including chi-square tests, t-tests, ANOVA, Tukey HSD, and logistic regression.

## Reproducing the workflow

The cleaned package contains final outputs and scripts, but some scripts preserve the original local working-directory paths from the source environment. Before rerunning scripts, update file paths as needed.

Recommended workflow:

1. Start from the cleaned dataset:

   ```text
   03_Data_Cleaning/cleaned_ai_detector_data.csv
   ```

2. Run the section-specific Python analysis scripts in `02_Scripts/` to regenerate summary and R-ready CSV files.

3. Run the section-specific R visualization scripts in `02_Scripts/` to regenerate PNG figures.

4. Use the Section 4.7 R scripts to regenerate inferential statistics, logistic regression outputs, and regression visualizations.

5. Compare regenerated files against the included outputs in:

   ```text
   04_Processed_Data_For_Visualization/
   05_Data_Visualization_Final_Figures/
   06_Data_Analysis_Outputs/
   ```

### Important path note

Some Python scripts expect `cleaned_ai_detector_data.csv` to be in the same folder as the script, while the cleaned package stores the dataset in `03_Data_Cleaning/`. Some R scripts also contain hardcoded Windows paths from the original analysis environment. To rerun the scripts, either copy the cleaned CSV into the expected script folders or update the file paths to point to `03_Data_Cleaning/cleaned_ai_detector_data.csv`.

## Cleanup notes

This final cleaned package was created by removing duplicate and draft materials from the original uploaded archive and retaining the final selected outputs. The cleanup documentation is stored in `07_Cleanup_Manifests/`.

Cleanup actions included:

- Removing a duplicate nested folder layer.
- Removing the original RAR archive after extraction.
- Removing exact duplicate data files.
- Removing draft or alternate visualization PNGs.
- Retaining one final version per major visualization.
- Retaining cleaner table CSV files where duplicate generated table files existed.
- Renaming unclear script filenames into clearer section-based folder names.

## Recommended citation or attribution

No formal citation file is included in the package. If this material is used in a thesis, dissertation, article, or presentation, cite or acknowledge the underlying study, dataset creator, and analysis author according to the requirements of the institution or publication.

## License

No license file is included in this package. Reuse, redistribution, or publication should follow the permissions attached to the original study materials and dataset.
