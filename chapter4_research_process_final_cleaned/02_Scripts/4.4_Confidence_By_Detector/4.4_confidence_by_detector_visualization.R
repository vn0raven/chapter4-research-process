# 4.4 Visualization 4: Confidence Score Summary by Detector
# R is used strictly for visualization only

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/4.4 Files")

confidence_detector <- read.csv(
  "chapter4_4_4_confidence_by_detector_R_ready.csv",
  stringsAsFactors = FALSE
)

confidence_detector$detector_name <- trimws(confidence_detector$detector_name)
confidence_detector$ai_confidence_score <- as.numeric(confidence_detector$ai_confidence_score)

confidence_detector <- confidence_detector[!is.na(confidence_detector$ai_confidence_score), ]

# Order detectors by median confidence score
median_order <- aggregate(
  ai_confidence_score ~ detector_name,
  data = confidence_detector,
  FUN = median
)

median_order <- median_order[order(median_order$ai_confidence_score), ]

confidence_detector$detector_name <- factor(
  confidence_detector$detector_name,
  levels = median_order$detector_name
)

figure_4_4 <- ggplot(
  confidence_detector,
  aes(x = detector_name, y = ai_confidence_score)
) +
  geom_boxplot(
    width = 0.55,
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
  labs(
    title = "AI Confidence Score Distribution Across Detectors",
    subtitle = "Higher scores indicate stronger detector confidence that the text is AI-generated.",
    x = "AI Text Detector",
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
    axis.title = element_text(size = 11, color = "black"),
    axis.text.x = element_text(size = 10, color = "black", angle = 35, hjust = 1),
    axis.text.y = element_text(size = 10, color = "black"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(color = "gray85", linewidth = 0.4),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.6),
    plot.margin = margin(t = 10, r = 15, b = 10, l = 10)
  )

print(figure_4_4)

ggsave(
  filename = "visualization_4_confidence_by_detector_final.png",
  plot = figure_4_4,
  width = 9,
  height = 5.5,
  dpi = 300
)