# 4.1 Visualization 1: Accuracy, FPR, and FNR by Detector
# R is used for visualization only
# Data was already prepared using Python and exported as CSV

# Install ggplot2 once if needed
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

# Set your working directory to the folder where your CSV is located
setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs")

# Check current folder
getwd()

# Read the CSV created from Python
performance_long <- read.csv(
  "chapter4_4_1_accuracy_fpr_fnr_by_detector_R_ready.csv",
  stringsAsFactors = FALSE
)

# Check if the data loaded correctly
print(performance_long)

# Make sure Percentage is numeric
performance_long$Percentage <- as.numeric(performance_long$Percentage)

# Order detectors by Accuracy for cleaner display
accuracy_order <- performance_long[
  performance_long$Metric == "Accuracy",
  c("detector_name", "Percentage")
]

accuracy_order <- accuracy_order[order(accuracy_order$Percentage), ]

performance_long$detector_name <- factor(
  performance_long$detector_name,
  levels = accuracy_order$detector_name
)

# Create horizontal grouped bar chart
figure_4_1 <- ggplot(
  performance_long,
  aes(x = Percentage, y = detector_name, fill = Metric)
) +
  geom_col(position = position_dodge(width = 0.8), width = 0.7) +
  geom_text(
    aes(label = paste0(Percentage, "%")),
    position = position_dodge(width = 0.8),
    hjust = -0.1,
    size = 3
  ) +
  labs(
    title = "Accuracy, False Positive Rate, and False Negative Rate by Detector",
    x = "Percentage",
    y = "AI Text Detector",
    fill = "Metric"
  ) +
  xlim(0, 90) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold", size = 14),
    axis.title = element_text(size = 11),
    axis.text = element_text(size = 10),
    legend.title = element_text(size = 10),
    legend.text = element_text(size = 9)
  )

# Display the chart in R
print(figure_4_1)