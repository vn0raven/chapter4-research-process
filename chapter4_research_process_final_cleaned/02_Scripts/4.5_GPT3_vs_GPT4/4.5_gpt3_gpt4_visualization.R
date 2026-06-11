# 4.5 Visualization 5: GPT-3 vs GPT-4 Accuracy and Mean AI Confidence Scores
# R is used strictly for visualization only

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/4.5 Files")

gpt_data <- read.csv(
  "chapter4_4_5_gpt3_gpt4_R_ready.csv",
  stringsAsFactors = FALSE
)

gpt_data$Percentage <- as.numeric(gpt_data$Percentage)

gpt_data$text_model <- factor(
  gpt_data$text_model,
  levels = c("GPT3", "GPT4"),
  labels = c("GPT-3", "GPT-4")
)

gpt_data$Metric <- factor(
  gpt_data$Metric,
  levels = c("Accuracy", "Mean AI Confidence Score")
)

# Highlight GPT-3 because it has the higher value in both panels
gpt_data$highlight <- ifelse(gpt_data$text_model == "GPT-3", "Higher", "Lower")

figure_4_5 <- ggplot(
  gpt_data,
  aes(x = text_model, y = Percentage, fill = highlight)
) +
  geom_col(
    width = 0.55,
    color = "black",
    linewidth = 0.5
  ) +
  geom_text(
    aes(label = sprintf("%.2f%%", Percentage)),
    vjust = -0.35,
    size = 3.8,
    color = "black"
  ) +
  facet_wrap(~ Metric, nrow = 1) +
  scale_fill_manual(
    values = c("Higher" = "black", "Lower" = "gray70")
  ) +
  labs(
    title = "GPT-3 vs GPT-4 Accuracy and Mean AI Confidence Scores",
    x = "AI Text Model",
    y = "Percentage"
  ) +
  scale_y_continuous(
    limits = c(0, 100),
    breaks = seq(0, 100, by = 25),
    expand = expansion(mult = c(0, 0.10))
  ) +
  theme_bw() +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold", size = 14, color = "black"),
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

print(figure_4_5)

ggsave(
  filename = "visualization_5_gpt3_vs_gpt4_accuracy_confidence_final.png",
  plot = figure_4_5,
  width = 8.5,
  height = 5.5,
  dpi = 300
)