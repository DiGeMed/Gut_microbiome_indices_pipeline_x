library(dplyr)
library(ggplot2)
library(RColorBrewer)
df<-read.csv("datasets/disease_healthy_ratio_2.csv")
# Summarize total disease counts per study
total_disease_counts <- summary_df %>%
  group_by(study_name) %>%
  summarise(total_disease_count = sum(disease_count)) %>%
  arrange(total_disease_count)

total_disease_counts$study_name <- factor(total_disease_counts$study_name, levels = total_disease_counts$study_name)

# Get number of unique studies
n_studies <- nrow(total_disease_counts)

# Select a suitable palette based on number of studies
palette_colors <- brewer.pal(min(max(3, n_studies), 12), "Set3")

# For more than 12 studies, interpolate palette or repeat colors
if (n_studies > 12) {
  palette_colors <- colorRampPalette(palette_colors)(n_studies)
}

plot_g<-ggplot(total_disease_counts, aes(x = total_disease_count, y = study_name, fill = study_name)) +
  geom_bar(stat = "identity") +
  scale_x_log10()+
  scale_fill_manual(values = palette_colors) +
  labs(
    title = "Total Disease Sample Count per Study",
    x = "Total Disease Sample Count (log scale)",
    y = "Study Name",
    
  ) +
  theme_minimal(base_size = 14) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "none"
  )
ggsave("datasets/total_disease_counts_per_study.png", plot = plot_g, width = 10, height = 6, dpi = 300)
plot_g
