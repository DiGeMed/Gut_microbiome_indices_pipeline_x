# === Config ===
batch_size <- 500
# === Read combined data (metadata + abundance matrix) ===
# Example: first columns = metadata, rest = abundance
# You can adapt the metadata_cols vector as needed
metadata_cols <- c("sample_id","study_name","subject_id",             
"body_site","antibiotics_current_use","study_condition","disease",              
 "age","age_category","gender","country")
df <- read.csv("datasets/clean_data_AB.csv", row.names = 1, check.names = FALSE)
rownames(df)<-df$sample_id
df_Control <- rownames(df[df$disease == "healthy", ])
# Split into abundance (numeric) and metadata
df_metadata <- df[, metadata_cols, drop = FALSE]
df_numeric  <- df[, !(names(df) %in% metadata_cols), drop = FALSE]

# === Prepare batches ===
n <- nrow(df_numeric)
batches <- split(1:n, ceiling(seq_along(1:n) / batch_size))

# === Placeholder for results ===
all_scores <- list()

# === Loop through batches ===
for (i in seq_along(batches)) {
  idx <- batches[[i]]
  batch_data <- df_numeric[idx, ]
  Healthy_grp <- intersect(df_Control, rownames(batch_data))
  df_score <- data.frame(
    Jaccard = Jaccard_Index(batch_data),
    Shannon = diversity(batch_data),
    HACK_Top_17_score = hack_top_17(batch_data),
    GMHI_score = GMHI(batch_data),
    Dysbiosis_score = dysbiosis_score(batch_data,Healthy_grp),
    Kendall_uniqueness_score = kendall_uniqueness(batch_data),
    GMHI_HACK_score = GMHI_hack_top_17(batch_data),
    Simpson = diversity(batch_data, index = "simpson"),
    Bray_Curtis = BrayCurtis_Index(batch_data)
  )
  
  all_scores[[i]] <- df_score
  cat("Processed batch", i, "of", length(batches),"\n")
}


# === Combine all batch scores ===
final_df_score <- do.call(rbind, all_scores)

# Add sample_id as column
final_df_score$sample_id <- df$sample_id

# Join with metadata
library(dplyr)
final_df_score <- final_df_score %>%
  left_join(df_metadata, by = "sample_id") %>%
  mutate(disease = ifelse(disease == "healthy", "healthy", "disease"))

# Save to file
write.csv(final_df_score, file = "datasets/curated_score_data_final_2.csv", row.names = FALSE)
