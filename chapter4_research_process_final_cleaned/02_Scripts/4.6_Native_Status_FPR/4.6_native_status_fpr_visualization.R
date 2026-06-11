# 4.6 Visualization 6: False Positive Rate by Native Speaker Status
# R is used strictly for visualization only

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  install.packages("ggplot2")
}

library(ggplot2)

setwd("C:/Users/dinga/Downloads/chapter4_prep_outputs/chapter4_Python_DataCleaningScripts/4.6 Files")

native_fpr <- read.csv(
  "chapter4_4_6_native_status_fpr_R_ready.csv",
  stringsAsFactors = FALSE
)

# Clean column names from CSV
names(native_fpr) <- trimws(names(native_fpr))

# Rename columns if R changed spaces/symbols into dots
names(native_fpr)[names(native_fpr) == "False.Positive.Rate...."] <- "FPR_Percentage"
names(native_fpr)[names(native_fpr) == "Native.Speaker.Status"] <- "Native_Status"

# If column names are still original, rename them too
names(native_fpr)[names(native_fpr) == "False Positive Rate (%)"] <- "FPR_Percentage"
names(native_fpr)[names(native_fpr) == "Native Speaker Status"] <- "Native_Status"

native_fpr$FPR_Percentage <- as.numeric(native_fpr$FPR_Percentage)

native_fpr$Highlight <- ifelse(
  native_fpr$FPR_Percentage == max(native_fpr$FPR_Percentage),
  "Higher FPR",
  "Lower FPR"
)

native_fpr$Native_Status <- factor(
  native_fpr$Native_Status,
  levels = native_fpr$Native_Status[order(native_fpr$FPR_Percentage)]
)

figure_4_6 <- ggplot(
  native_fpr,
  aes(x = Native_Status, y = FPR_Percentage, fill = Highlight)
) +
  geom_col(width = 0.6, color = "black", linewidth = 0.5) +
  geom_text(
    aes(label = sprintf("%.2f%%", FPR_Percentage)),
    vjust = -0.35,
    size = 3.8,
    color = "black"
  ) +
  scale_fill_manual(
    values = c("Higher FPR" = "black", "Lower FPR" = "gray70")
  ) +
  labs(
    title = "False Positive Rate by Native Speaker Status",
    x = "Human-Written Text Group",
    y = "False Positive Rate (%)"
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
    axis.title = element_text(size = 11, color = "black"),
    axis.text = element_text(size = 10, color = "black"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(color = "gray85", linewidth = 0.4),
    panel.border = element_rect(color = "black", fill = NA, linewidth = 0.6),
    plot.margin = margin(t = 10, r = 15, b = 10, l = 10)
  )

print(figure_4_6)

ggsave(
  filename = "visualization_6_native_vs_non_native_false_positive_rate_final.png",
  plot = figure_4_6,
  width = 7,
  height = 5.5,
  dpi = 300
)