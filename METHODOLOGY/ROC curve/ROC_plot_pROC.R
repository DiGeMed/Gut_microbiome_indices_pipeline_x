library(pROC)
library(ggplot2)
library(dplyr)

# Load data
df <- read.csv("datasets/curated_score_data_final_2.csv")
df <- df %>%
  mutate(disease = ifelse(disease == "healthy", "healthy", "disease"))
df$disease <- factor(df$disease, levels = c("disease", "healthy"))

# Features to evaluate
features <- colnames(df)[1:9]
features
# Compute ROC list with Dysbiosis exception
roc_list <- lapply(features, function(feat) {
  dir <- if (grepl("dysbiosis", feat, ignore.case = TRUE)|grepl("Kendall", feat, ignore.case = TRUE)) ">" else "<"
  roc_obj <- roc(df$disease, df[[feat]], levels = c("disease", "healthy"), direction = dir)
  auc_val <- auc(roc_obj)
  list(name = feat, roc = roc_obj, auc = auc_val)
})

# Create labels with AUC values
roc_list <- lapply(roc_list, function(x) {
  x$label <- paste0(x$name, " (AUC = ", round(x$auc, 3), ")")
  return(x)
})

# Prepare dataframe for ggplot
roc_df <- do.call(rbind, lapply(roc_list, function(x) {
  data.frame(
    Specificity = rev(x$roc$specificities),
    Sensitivity = rev(x$roc$sensitivities),
    Model = x$label
  )
}))

# Plot all ROC curves with AUC in the legend
ggplot(roc_df, aes(x = 1 - Specificity, y = Sensitivity, color = Model, linetype = Model)) +
  geom_line(size = 1.2) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray") +
  theme_minimal(base_size = 14) +
  labs(
    title = "ROC Curves with AUC Scores",
    x = "False Positive Rate (1 - Specificity)",
    y = "True Positive Rate (Sensitivity)",
    color = "Model",
    linetype = "Model"
  ) +
  theme(
    legend.position = "bottom",
    plot.title = element_text(hjust = 0.5, face = "bold"),
    panel.grid.minor = element_blank()
  )
# Print AUC values for all models
auc_table <- data.frame(
  Feature = sapply(roc_list, `[[`, "name"),
  AUC = round(sapply(roc_list, `[[`, "auc"), 3)
)

print(auc_table)


best_thresholds <- lapply(roc_list, function(x) {
  coords_df <- coords(
    x$roc,
    "best",                # Optimal threshold
    best.method = "youden",# Youden's J statistic
    ret = c("threshold", "sensitivity", "specificity", "accuracy"),
    transpose = FALSE
  )
  data.frame(
    Feature = x$name,
    Threshold = coords_df["threshold"],
    Sensitivity = coords_df["sensitivity"],
    Specificity = coords_df["specificity"],
    Accuracy = coords_df["accuracy"],
    AUC = round(x$auc, 3)
  )
})

best_thresholds_df <- do.call(rbind, best_thresholds)

# View table
print(best_thresholds_df)
rownames(best_thresholds_df)<-rownames(NULL)
best_thresholds_df[, sapply(best_thresholds_df, is.numeric)] <- 
  signif(best_thresholds_df[, sapply(best_thresholds_df, is.numeric)], 2)

print(best_thresholds_df)
