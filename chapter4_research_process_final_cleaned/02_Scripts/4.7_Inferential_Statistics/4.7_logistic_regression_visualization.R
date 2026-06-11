# 4.7 Logistic Regression Visualization
# Predicted Probability Plot for Correct Detector Classification

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts")

df <- read.csv(
  "cleaned_ai_detector_data.csv",
  stringsAsFactors = FALSE
)

df$actual_label <- trimws(df$actual_label)
df$predicted_label <- trimws(df$predicted_label)
df$detector_name <- trimws(df$detector_name)
df$text_model <- trimws(df$text_model)
df$ai_confidence_score <- as.numeric(df$ai_confidence_score)

df$correct <- ifelse(df$actual_label == df$predicted_label, 1, 0)

model_data <- df[
  !is.na(df$ai_confidence_score) &
    df$text_model %in% c("GPT3", "GPT4", "Human"),
  c("correct", "ai_confidence_score", "detector_name", "text_model")
]

model_data$detector_name <- factor(
  model_data$detector_name,
  levels = c(
    "Crossplag",
    "GPTZero",
    "HFOpenAI",
    "OriginalityAI",
    "Quil",
    "Sapling",
    "ZeroGPT"
  )
)

model_data$text_model <- factor(
  model_data$text_model,
  levels = c("GPT3", "GPT4", "Human")
)

logit_model <- glm(
  correct ~ ai_confidence_score + detector_name + text_model,
  data = model_data,
  family = binomial
)

prediction_grid <- expand.grid(
  ai_confidence_score = seq(0, 1, length.out = 100),
  detector_name = "Crossplag",
  text_model = c("GPT3", "GPT4", "Human")
)

prediction_grid$detector_name <- factor(
  prediction_grid$detector_name,
  levels = levels(model_data$detector_name)
)

prediction_grid$text_model <- factor(
  prediction_grid$text_model,
  levels = levels(model_data$text_model)
)

pred <- predict(
  logit_model,
  newdata = prediction_grid,
  type = "link",
  se.fit = TRUE
)

prediction_grid$fit <- pred$fit
prediction_grid$se <- pred$se.fit

prediction_grid$predicted_probability <- plogis(prediction_grid$fit)
prediction_grid$lower_ci <- plogis(prediction_grid$fit - 1.96 * prediction_grid$se)
prediction_grid$upper_ci <- plogis(prediction_grid$fit + 1.96 * prediction_grid$se)

prediction_grid$text_model_label <- factor(
  prediction_grid$text_model,
  levels = c("GPT3", "GPT4", "Human"),
  labels = c("GPT-3", "GPT-4", "Human")
)

figure_7 <- ggplot(
  prediction_grid,
  aes(
    x = ai_confidence_score,
    y = predicted_probability,
    linetype = text_model_label
  )
) +
  geom_ribbon(
    aes(
      ymin = lower_ci,
      ymax = upper_ci,
      group = text_model_label
    ),
    fill = "gray75",
    alpha = 0.35
  ) +
  geom_line(
    color = "black",
    linewidth = 1
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.25),
    labels = function(x) paste0(x * 100, "%")
  ) +
  scale_x_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.25)
  ) +
  labs(
    title = NULL,
    x = "AI Confidence Score",
    y = "Predicted Probability of Correct Classification",
    linetype = "Text Model"
  ) +
  theme_bw() +
  theme(
    legend.position = "bottom",
    axis.title = element_text(size = 11, color = "black"),
    axis.text = element_text(size = 10, color = "black"),
    legend.title = element_text(size = 10, color = "black"),
    legend.text = element_text(size = 9, color = "black"),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "gray85", linewidth = 0.4),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.6)
  )

print(figure_7)

ggsave(
  filename = "figure_7_predicted_probability_correct_classification.png",
  plot = figure_7,
  width = 8,
  height = 5,
  dpi = 300
)