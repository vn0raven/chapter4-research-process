# 4.7 Inferential Statistical Results
# R is used for chi-square, t-test, ANOVA, and logistic regression

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts")

df <- read.csv("cleaned_ai_detector_data.csv", stringsAsFactors = FALSE)

df$actual_label <- trimws(df$actual_label)
df$predicted_label <- trimws(df$predicted_label)
df$detector_name <- trimws(df$detector_name)
df$text_model <- trimws(df$text_model)
df$native_speaker_status <- trimws(df$native_speaker_status)
df$ai_confidence_score <- as.numeric(df$ai_confidence_score)

df$error_type <- ifelse(
  df$actual_label == "AI" & df$predicted_label == "AI", "TP",
  ifelse(
    df$actual_label == "Human" & df$predicted_label == "Human", "TN",
    ifelse(
      df$actual_label == "Human" & df$predicted_label == "AI", "FP",
      ifelse(
        df$actual_label == "AI" & df$predicted_label == "Human", "FN",
        "Unclassified"
      )
    )
  )
)

df$correct <- df$actual_label == df$predicted_label
df$correct_int <- ifelse(df$correct == TRUE, 1, 0)

cramers_v <- function(tbl, chi_sq) {
  n <- sum(tbl)
  min_dim <- min(dim(tbl)) - 1
  sqrt(chi_sq / (n * min_dim))
}

results <- data.frame(
  Test = character(),
  Variables_Tested = character(),
  Statistic = character(),
  P_Value = character(),
  Effect_Size = character(),
  Decision = character(),
  stringsAsFactors = FALSE
)

add_result <- function(test, variables, statistic, p_value, effect_size = "") {
  decision <- ifelse(p_value < 0.05, "Reject H0", "Fail to reject H0")
  p_display <- ifelse(p_value < 0.001, "< .001", sprintf("%.4f", p_value))
  
  results <<- rbind(
    results,
    data.frame(
      Test = test,
      Variables_Tested = variables,
      Statistic = statistic,
      P_Value = p_display,
      Effect_Size = effect_size,
      Decision = decision,
      stringsAsFactors = FALSE
    )
  )
}

# Chi-square 1: Detector type vs correctness
tbl_detector_correct <- table(df$detector_name, df$correct)
chi_detector_correct <- chisq.test(tbl_detector_correct)

add_result(
  "Chi-square test",
  "Detector type x Prediction correctness",
  paste0("χ²(", chi_detector_correct$parameter, ") = ", round(chi_detector_correct$statistic, 2)),
  chi_detector_correct$p.value,
  paste0("Cramer's V = ", round(cramers_v(tbl_detector_correct, chi_detector_correct$statistic), 3))
)

# Chi-square 2: Detector type vs error type
tbl_detector_error <- table(df$detector_name, df$error_type)
chi_detector_error <- chisq.test(tbl_detector_error)

add_result(
  "Chi-square test",
  "Detector type x Error type",
  paste0("χ²(", chi_detector_error$parameter, ") = ", round(chi_detector_error$statistic, 2)),
  chi_detector_error$p.value,
  paste0("Cramer's V = ", round(cramers_v(tbl_detector_error, chi_detector_error$statistic), 3))
)

# Chi-square 3: Native status vs predicted label for human texts only
human_df <- df[
  df$actual_label == "Human" &
    df$native_speaker_status %in% c("Yes", "No"),
]

tbl_native_predicted <- table(human_df$native_speaker_status, human_df$predicted_label)
chi_native_predicted <- chisq.test(tbl_native_predicted)

add_result(
  "Chi-square test",
  "Native speaker status x Predicted label",
  paste0("χ²(", chi_native_predicted$parameter, ") = ", round(chi_native_predicted$statistic, 2)),
  chi_native_predicted$p.value,
  paste0("Cramer's V = ", round(cramers_v(tbl_native_predicted, chi_native_predicted$statistic), 3))
)

# Chi-square 4: GPT-3 vs GPT-4 correctness for AI texts only
ai_df <- df[df$text_model %in% c("GPT3", "GPT4"), ]

tbl_model_correct <- table(ai_df$text_model, ai_df$correct)
chi_model_correct <- chisq.test(tbl_model_correct)

add_result(
  "Chi-square test",
  "AI model type x Prediction correctness",
  paste0("χ²(", chi_model_correct$parameter, ") = ", round(chi_model_correct$statistic, 2)),
  chi_model_correct$p.value,
  paste0("Cramer's V = ", round(cramers_v(tbl_model_correct, chi_model_correct$statistic), 3))
)

# T-test: GPT-3 vs GPT-4 confidence scores
ttest_gpt <- t.test(
  ai_confidence_score ~ text_model,
  data = ai_df
)

add_result(
  "Independent samples t-test",
  "GPT-3 vs GPT-4 AI confidence score",
  paste0("t = ", round(ttest_gpt$statistic, 2)),
  ttest_gpt$p.value,
  ""
)

# ANOVA: confidence scores across detectors
anova_model <- aov(ai_confidence_score ~ detector_name, data = df)
anova_summary <- summary(anova_model)

anova_f <- anova_summary[[1]][["F value"]][1]
anova_p <- anova_summary[[1]][["Pr(>F)"]][1]
anova_df1 <- anova_summary[[1]][["Df"]][1]
anova_df2 <- anova_summary[[1]][["Df"]][2]

add_result(
  "One-way ANOVA",
  "Detector type x AI confidence score",
  paste0("F(", anova_df1, ", ", anova_df2, ") = ", round(anova_f, 2)),
  anova_p,
  ""
)

# Logistic regression
logistic_df <- df[
  !is.na(df$ai_confidence_score) &
    df$text_model %in% c("Human", "GPT3", "GPT4"),
  c("correct_int", "ai_confidence_score", "detector_name", "text_model")
]

logistic_df$detector_name <- as.factor(logistic_df$detector_name)
logistic_df$text_model <- as.factor(logistic_df$text_model)

logit_model <- glm(
  correct_int ~ ai_confidence_score + detector_name + text_model,
  data = logistic_df,
  family = binomial
)

logit_summary <- summary(logit_model)

logistic_results <- data.frame(
  Term = rownames(logit_summary$coefficients),
  Coefficient = logit_summary$coefficients[, "Estimate"],
  P_Value = logit_summary$coefficients[, "Pr(>|z|)"],
  Odds_Ratio = exp(coef(logit_model)),
  stringsAsFactors = FALSE
)

logistic_results$Decision <- ifelse(
  logistic_results$P_Value < 0.05,
  "Significant",
  "Not significant"
)

logistic_results$Coefficient <- round(logistic_results$Coefficient, 4)
logistic_results$Odds_Ratio <- round(logistic_results$Odds_Ratio, 4)
logistic_results$P_Value <- ifelse(
  logistic_results$P_Value < 0.001,
  "< .001",
  sprintf("%.4f", logistic_results$P_Value)
)

results <- rbind(
  results,
  data.frame(
    Test = "Binary logistic regression",
    Variables_Tested = "Correctness predicted by confidence score, detector type, and text model",
    Statistic = "Model coefficients and odds ratios exported separately",
    P_Value = "See logistic regression CSV",
    Effect_Size = "Odds Ratio",
    Decision = "Significant predictors identified",
    stringsAsFactors = FALSE
  )
)

write.csv(
  results,
  "chapter4_4_7_inferential_results_summary.csv",
  row.names = FALSE
)

write.csv(
  logistic_results,
  "chapter4_4_7_logistic_regression_results.csv",
  row.names = FALSE
)

write.csv(
  as.data.frame.matrix(tbl_detector_correct),
  "chapter4_4_7_chi_detector_correct_table.csv"
)

write.csv(
  as.data.frame.matrix(tbl_detector_error),
  "chapter4_4_7_chi_detector_error_type_table.csv"
)

write.csv(
  as.data.frame.matrix(tbl_native_predicted),
  "chapter4_4_7_chi_native_predicted_table.csv"
)

write.csv(
  as.data.frame.matrix(tbl_model_correct),
  "chapter4_4_7_chi_model_correct_table.csv"
)

print(results)
print(logistic_results)

print("Inferential result CSV files created successfully.")