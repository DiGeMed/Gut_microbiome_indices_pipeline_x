# ==== LOAD PACKAGES ====
library(ggplot2)
library(dplyr)
library(tidyr)

# ==== CONFIG ====
input_file <- "./datasets/curated_score_data_final_2.csv"
label_column <- "disease"
positive_class <- "healthy"

# ==== LOAD DATA ====
df <- read.csv(input_file)
df <- df %>%
  mutate(disease = ifelse(disease == "healthy", "healthy", "disease"))

df$Label <- ifelse(df[[label_column]] == positive_class, 1, 0)

# ==== DETECT SCORE COLUMNS ====
score_columns <- df %>% 
  select(where(is.numeric)) %>% 
  select(-Label) %>% 
  colnames()
score_columns<-score_columns[1:9]
# ==== FUNCTION TO COMPUTE ROC + AUC FOR A SCORE COLUMN ====
get_roc_data <- function(score_column) {
  df_sorted <- df[order(df[[score_column]]), ]
  thresholds <- seq(min(df_sorted[[score_column]]), max(df_sorted[[score_column]]), length.out = 100)
  
  TPR <- FPR <- ACC <- numeric(length(thresholds))
  
  for (i in seq_along(thresholds)) {
    thresh <- thresholds[i]
    
    # Invert logic only for Dysbiosis_Score
    pred <- if (score_column == "Dysbiosis_score" | score_column=="Kendall_uniqueness_score") {
      ifelse(df_sorted[[score_column]] >= thresh, 0, 1)  # Higher = Diseased
    } else {
      ifelse(df_sorted[[score_column]] >= thresh, 1, 0)  # Lower = Diseased (default)
    }
    
    TP <- sum(pred == 1 & df_sorted$Label == 1)
    FP <- sum(pred == 1 & df_sorted$Label == 0)
    TN <- sum(pred == 0 & df_sorted$Label == 0)
    FN <- sum(pred == 0 & df_sorted$Label == 1)
    
    TPR[i] <- ifelse((TP + FN) == 0, NA, TP / (TP + FN))
    FPR[i] <- ifelse((FP + TN) == 0, NA, FP / (FP + TN))
    ACC[i] <- (TP + TN) / (TP + FP + TN + FN)
  }
  
  df_roc <- data.frame(
    Threshold = thresholds,
    TPR = TPR,
    FPR = FPR,
    Accuracy = ACC,
    Score = score_column
  )
  
  df_roc$YoudenJ <- df_roc$TPR - df_roc$FPR
  best_idx <- which.max(df_roc$YoudenJ)
  best_point <- df_roc[best_idx, ]
  
  df_roc_sorted <- df_roc[order(df_roc$FPR), ]
  auc <- sum(diff(df_roc_sorted$FPR) * zoo::rollmean(df_roc_sorted$TPR, 2))
  
  df_roc$AUC <- auc
  df_roc$BestFPR <- best_point$FPR
  df_roc$BestTPR <- best_point$TPR
  df_roc$BestThreshold <- best_point$Threshold
  
  return(df_roc)
}

# ==== APPLY FUNCTION TO ALL SCORES ====
all_roc_data <- bind_rows(lapply(score_columns, get_roc_data))

# ==== PLOT WITH GGPLOT2 ====
# ==== EXTRACT BEST THRESHOLD POINTS ====
best_points_df <- all_roc_data %>%
  group_by(Score) %>%
  filter(Threshold == BestThreshold[1]) %>% 
  slice(1)  # just to be safe, take the first occurrence

# ==== PLOT WITH GGPLOT2 (Updated) ====
# ==== PLOT WITH BEST THRESHOLD AND LABEL ====
ggplot(all_roc_data, aes(x = FPR, y = TPR)) +
  geom_line(color = "steelblue", size = 1.2) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray") +
  
  # Add red dot for best threshold
  geom_point(data = best_points_df, aes(x = FPR, y = TPR), 
             color = "red", size = 3, shape = 21, fill = "white") +
  
  # Add text label with threshold value
  geom_text(
    data = best_points_df,
    aes(x = FPR, y = TPR, label = paste0("Threshold: ", round(Threshold, 3))),
    vjust = -1, hjust = 0.5,
    color = "black", size = 3.5, fontface = "italic"
  ) +
  
  # Add AUC value
  geom_text(
    data = best_points_df,
    aes(x = 0.65, y = 0.15, label = paste("AUC =", round(AUC, 3))),
    inherit.aes = FALSE,
    size = 4,
    color = "black"
  ) +
  
  facet_wrap(~ Score, scales = "free") +
  theme_minimal(base_size = 14) +
  labs(
    title = "ROC Curve with Best Threshold for Each Score",
    subtitle = "Red point = Best threshold (Youden's J)",
    x = "False Positive Rate (1 - Specificity)",
    y = "True Positive Rate (Sensitivity)"
  ) +
  theme(
    strip.text = element_text(face = "bold", size = 13),
    plot.title = element_text(face = "bold", size = 18),
    plot.subtitle = element_text(size = 13)
  )
# ==== BEST THRESHOLD TABLE WITH SIGNIF(., 2) ====
# ==== BEST THRESHOLD TABLE WITH SPECIFICITY & SENSITIVITY ====
best_threshold_table <- best_points_df %>%
  mutate(
    Sensitivity = TPR,
    Specificity = 1 - FPR
  ) %>%
  select(
    Score,
    Threshold,
    Sensitivity,
    Specificity,
    Accuracy,
    AUC
  ) %>%
  mutate(across(where(is.numeric), ~ signif(.x, 2))) %>%
  arrange(desc(AUC))

# Print the table
print(best_threshold_table)

