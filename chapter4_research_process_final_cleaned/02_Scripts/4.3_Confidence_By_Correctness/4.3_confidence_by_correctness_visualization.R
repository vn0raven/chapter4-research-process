# 4.3 Visualization 3: Confidence Score by Correctness and Actual Label
# Updated research-style version
# R is used strictly for visualization only

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

# Save the figure inside the 4.3 Files folder
setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/4.3 Files")

# Read cleaned dataset from the main folder
clean <- read.csv(
  "C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/cleaned_ai_detector_data.csv",
  stringsAsFactors = FALSE
)

clean$actual_label <- trimws(clean$actual_label)
clean$predicted_label <- trimws(clean$predicted_label)
clean$ai_confidence_score <- as.numeric(clean$ai_confidence_score)

clean$correct_status <- ifelse(
  clean$actual_label == clean$predicted_label,
  "Correct",
  "Incorrect"
)

clean <- clean[!is.na(clean$ai_confidence_score), ]

clean$correct_status <- factor(
  clean$correct_status,
  levels = c("Incorrect", "Correct")
)

clean$actual_label <- factor(
  clean$actual_label,
  levels = c("Human", "AI"),
  labels = c("Actual Human Text", "Actual AI Text")
)

figure_4_3 <- ggplot(
  clean,
  aes(x = correct_status, y = ai_confidence_score)
) +
  geom_boxplot(
    width = 0.50,
    fill = "gray80",
    color = "black",
    outlier.shape = NA,
    linewidth = 0.6
  ) +
  geom_jitter(
    width = 0.10,
    height = 0,
    alpha = 0.08,
    size = 0.65,
    color = "black"
  ) +
  facet_wrap(~ actual_label, nrow = 1) +
  labs(
    title = "AI Confidence Score Distribution by Prediction Correctness",
    subtitle = "Higher scores indicate stronger detector confidence that the text is AI-generated.",
    x = "Prediction Correctness",
    y = "AI Confidence Score"
  ) +
  scale_y_continuous(
    breaks = seq(0, 1, by = 0.25),
    labels = sprintf("%.2f", seq(0, 1, by = 0.25))
  ) +
  coord_cartesian(ylim = c(0, 1)) +
  theme_bw() +
  theme(
    plot.title = element_text(face = "bold", size = 14, color = "black"),
    plot.subtitle = element_text(size = 10, color = "black"),
    strip.text = element_text(face = "bold", size = 11, color = "black"),
    axis.title = element_text(size = 11, color = "black"),
    axis.text = element_text(size = 10, color = "black"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(color = "gray85", linewidth = 0.4),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.6),
    panel.spacing = unit(0.8, "lines"),
    plot.margin = margin(t = 10, r = 15, b = 10, l = 10)
  )

print(figure_4_3)

ggsave(
  filename = "visualization_3_confidence_by_correctness_actual_label_final_updated.png",
  plot = figure_4_3,
  width = 9,
  height = 5.5,
  dpi = 300
)