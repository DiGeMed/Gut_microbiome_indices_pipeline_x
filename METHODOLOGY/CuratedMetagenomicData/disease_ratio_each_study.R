library(curatedMetagenomicData)
library(dplyr)
library(stringr)

data("sampleMetadata")

# Step 1: Filter and count samples by study and disease, and add year
filtered_counts <- sampleMetadata %>%
  filter(age > 18, age_category %in% c("adult", "senior"),body_site %in% "stool") %>%
  group_by(study_name, disease) %>%
  summarise(sample_count = n(), .groups = "drop") %>%
  mutate(year = str_extract(study_name, "[^_]+$"))

# Verify 'year' column exists in filtered_counts
print(colnames(filtered_counts))

# Step 2: Extract healthy samples count per study
healthy_df <- filtered_counts %>%
  filter(tolower(disease) == "healthy") %>%
  select(study_name, year, healthy_count = sample_count)

# Verify 'year' column in healthy_df
print(colnames(healthy_df))

# Step 3: Extract disease samples count per study (exclude healthy)
disease_df <- filtered_counts %>%
  filter(tolower(disease) != "healthy") %>%
  dplyr::rename(disease_count = sample_count, disease_name = disease) %>%
  select(study_name, year, disease_name, disease_count)

# Verify columns in disease_df
print(colnames(disease_df))

# Step 4: Join healthy counts on disease counts per study AND year
summary_df <- disease_df %>%
  left_join(healthy_df, by = c("study_name", "year")) %>%
  mutate(
    healthy_count = ifelse(is.na(healthy_count), 0, healthy_count),
    ratio = paste0(healthy_count, ":", disease_count)
  ) %>%
  select(study_name, year, healthy_count, disease_name, disease_count, ratio)

print(summary_df)
library(dplyr)

# Extract unique study_name and pmid mapping from sampleMetadata
pmid_df <- sampleMetadata %>%
  select(study_name, PMID) %>%
  distinct()

# Left join pmid onto summary_df by study_name
summary_with_pmid <- summary_df %>%
  left_join(pmid_df, by = "study_name")

print(summary_with_pmid)

write.csv(summary_with_pmid,"datasets/disease_healthy_ratio_2.csv")
