# 4.2 Visualization 2: Distribution of Classification Outcomes by Detector
# Manual stacked bar chart
# Labels centered inside their own segment
# White text only on dark True Positive segments

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/4.2 Files")

error_data <- read.csv(
  "chapter4_4_2_error_type_by_detector_R_ready.csv",
  stringsAsFactors = FALSE
)

error_data$Percentage <- as.numeric(error_data$Percentage)

error_data$error_type <- factor(
  error_data$error_type,
  levels = c("TP", "TN", "FP", "FN"),
  labels = c("True Positive", "True Negative", "False Positive", "False Negative")
)

# Detector order from top to bottom
detector_order <- c(
  "OriginalityAI",
  "ZeroGPT",
  "HFOpenAI",
  "Sapling",
  "Crossplag",
  "GPTZero",
  "Quil"
)

# Segment order from left to right
stack_order <- c(
  "False Negative",
  "False Positive",
  "True Negative",
  "True Positive"
)

error_data$detector_name <- factor(
  error_data$detector_name,
  levels = detector_order
)

error_data$error_type <- factor(
  error_data$error_type,
  levels = stack_order
)

# Numeric y-position so the first detector appears at the top
error_data$y_pos <- match(
  as.character(error_data$detector_name),
  rev(detector_order)
)

# Sort data for manual stacking
error_data <- error_data[
  order(error_data$detector_name, error_data$error_type),
]

# Manually compute segment start, end, and center positions
error_data$xmin <- ave(
  error_data$Percentage,
  error_data$detector_name,
  FUN = function(x) c(0, head(cumsum(x), -1))
)

error_data$xmax <- ave(
  error_data$Percentage,
  error_data$detector_name,
  FUN = cumsum
)

error_data$x_mid <- (error_data$xmin + error_data$xmax) / 2

# Show labels only for readable segment sizes
error_data$Label <- ifelse(
  error_data$Percentage >= 5,
  sprintf("%.2f%%", error_data$Percentage),
  ""
)

# White text only on the dark True Positive segment
error_data$LabelColor <- ifelse(
  error_data$error_type == "True Positive",
  "white",
  "black"
)

figure_4_2 <- ggplot(error_data) +
  geom_rect(
    aes(
      xmin = xmin,
      xmax = xmax,
      ymin = y_pos - 0.35,
      ymax = y_pos + 0.35,
      fill = error_type
    ),
    color = "black",
    linewidth = 0.4
  ) +
  geom_text(
    aes(
      x = x_mid,
      y = y_pos,
      label = Label,
      color = LabelColor
    ),
    size = 3.0
  ) +
  scale_color_identity() +
  scale_fill_manual(
    values = c(
      "True Positive" = "gray20",
      "True Negative" = "gray45",
      "False Positive" = "gray75",
      "False Negative" = "gray92"
    ),
    breaks = c(
      "True Positive",
      "True Negative",
      "False Positive",
      "False Negative"
    )
  ) +
  scale_x_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, by = 25),
    expand = expansion(mult = c(0, 0.02))
  ) +
  scale_y_continuous(
    breaks = 1:length(detector_order),
    labels = rev(detector_order)
  ) +
  labs(
    title = "Distribution of Classification Outcomes by Detector",
    x = "Percentage within Detector",
    y = "AI Text Detector",
    fill = "Classification Outcome"
  ) +
  theme_bw() +
  theme(
    plot.title = element_text(face = "bold", size = 14, color = "black"),
    axis.title = element_text(size = 11, color = "black"),
    axis.text = element_text(size = 9, color = "black"),
    legend.title = element_text(size = 10, color = "black"),
    legend.text = element_text(size = 9, color = "black"),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    panel.grid.major.x = element_line(color = "gray80", linewidth = 0.4),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.6)
  )

print(figure_4_2)

ggsave(
  filename = "visualization_2_classification_outcomes_by_detector_centered_labels.png",
  plot = figure_4_2,
  width = 9.5,
  height = 6,
  dpi = 300
)