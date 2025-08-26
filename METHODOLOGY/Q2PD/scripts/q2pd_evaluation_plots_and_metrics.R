library(curatedMetagenomicData)
library(dplyr)
library(pROC)
library(caret)
library(ggplot2)

# Load data and prepare
q2pd_df <- read.csv("Result_Output/result_q2PD_df.csv")
sample_metadata <- sampleMetadata
q2pd_df[sapply(q2pd_df, is.numeric)] <- signif(q2pd_df[sapply(q2pd_df, is.numeric)], 2)
# Create binary prediction from Dysbiosis_score with threshold 0.38
q2pd_df <- q2pd_df %>%
  mutate(disease = ifelse(Dysbiosis_score > 0.38, "healthy", "IBD"))

# Rename sample_id to SampleID in sample_metadata for join
sample_metadata <- sample_metadata %>%
  dplyr::rename( SampleID=sample_id)

# Perform left join on SampleID between q2pd_df and sample_metadata (adding true disease info)
q2pdf_joined <- q2pd_df %>%
  left_join(select(sample_metadata, SampleID, disease), by = "SampleID") 

q2pdf_joined <- q2pdf_joined %>%
  dplyr::rename( predictor=disease.x,actual=disease.y)

# Convert predicted and actual disease columns to factors with levels
q2pdf_joined <- q2pdf_joined %>%
  mutate(
      predictor = factor(predictor, levels = c("healthy", "IBD")),
    actual = factor(actual, levels = c("healthy", "IBD")),
    disease_binary = ifelse(actual == "IBD", 1, 0)
  )

# ROC analysis using Dysbiosis_score and true labels
roc_obj <- roc(q2pdf_joined$disease_binary, q2pdf_joined$Dysbiosis_score, direction = ">")

# Calculate AUC
auc_value <- auc(roc_obj)

# Best threshold according to Youden's index
best_threshold <- coords(roc_obj, "best", ret = "threshold", best.method = "youden")

# Predictions at threshold 0.38 for confusion matrix
q2pdf_joined <- q2pdf_joined %>%
  mutate(predicted_class = ifelse(Dysbiosis_score >= 0.38, "IBD", "healthy"),
         predicted_class = factor(predicted_class, levels = c("healthy", "IBD")))

# Confusion matrix at threshold 0.38 (between predicted_class and disease.y)
conf_mat <- confusionMatrix(q2pdf_joined$predicted_class, q2pdf_joined$actual)

# Create data frame of confusion matrix for plotting
conf_df <- as.data.frame(conf_mat$table)

library(PRROC)

# Prepare labels and scores for PR curve
labels_binary <- ifelse(q2pdf_joined$actual == "IBD", 1, 0)
scores <- q2pdf_joined$Dysbiosis_score

# Separate scores by class for PRROC
fg <- scores[labels_binary == 1]  # positives
bg <- scores[labels_binary == 0]  # negatives

# Compute PR curve and AUC
pr <- pr.curve(scores.class0 = fg, scores.class1 = bg, curve = TRUE)

# Open PDF device
pdf("Result_Output/q2pdf_analysis_plots.pdf", width = 8, height = 6)

# ROC curve plot
plot(roc_obj, main = sprintf("ROC Curve (AUC = %.3f)", auc_value))
grid()

# PR curve plot with AUC in title
plot(pr, main = sprintf("Precision-Recall Curve (AUC = %.3f)", pr$auc.integral))

# Confusion matrix heatmap plot (explicit print for ggplot)
print(
  ggplot(conf_df, aes(x = Reference, y = Prediction, fill = Freq)) +
    geom_tile(color = "black") +
    geom_text(aes(label = Freq), size = 8) +
    scale_fill_gradient(low = "white", high = "steelblue") +
    theme_minimal() +
    labs(title = "Confusion Matrix at Threshold 0.38", x = "Actual Disease Status", y = "Predicted Disease Status") +
    theme(
      axis.text = element_text(size = 14),
      axis.title = element_text(size = 16),
      plot.title = element_text(size = 18, face = "bold", hjust = 0.5)
    )
)

dev.off()


# Calculate F1 score and other important metrics manually or from confusion matrix
precision <- conf_mat$byClass["Pos Pred Value"]
recall <- conf_mat$byClass["Sensitivity"]
f1_score <- 2 * (precision * recall) / (precision + recall)

# Prepare evaluation metrics table including confusion matrix statistics plus F1 and others
# Create a one-row data frame with metrics as column names
eval_metrics_row <- data.frame(
  AUC = round(auc_value, 3),
  Best_Threshold = round(best_threshold, 3),
  Accuracy = round(conf_mat$overall["Accuracy"], 3),
  Sensitivity =  round(conf_mat$byClass["Sensitivity"], 3),
  Specificity = round(conf_mat$byClass["Specificity"], 3),
  Precision = round(precision, 3),
  F1_Score = round(f1_score, 3),
  Kappa = round(conf_mat$overall["Kappa"], 3)
)

# Print the result
rownames(eval_metrics_row)<-"Values"
eval_metrics_row<-t(eval_metrics_row)
# Save evaluation metrics table as CSV
write.csv(q2pdf_joined,"Result_Output/q2PD_withLabels")
write.csv(eval_metrics_row, "Result_Output/q2pd_evaluation_metrics.csv", row.names = TRUE)

