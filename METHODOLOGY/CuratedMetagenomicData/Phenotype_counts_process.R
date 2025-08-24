library(curatedMetagenomicData)
df<-read.csv("datasets/clean_data_AB.csv")

count_disease <- list()

for (i in unique(df$disease)) {
  count_disease[[i]] <- sum(df$disease == i)
}
print(count_disease)

separated_counts <- list()
for (disease_combo in names(count_disease)) {
  diseases <- unlist(strsplit(disease_combo, ";"))
  count_value <- count_disease[[disease_combo]]  # Use double brackets
  
  for (disease in diseases) {
    if (!is.null(separated_counts[[disease]])) {
      separated_counts[[disease]] <- separated_counts[[disease]] + count_value
    } else {
      separated_counts[[disease]] <- count_value
    }
  }
}

final_counts <- unlist(separated_counts)
print(final_counts)
disease_phenotype<-as.data.frame(final_counts)
colnames(disease_phenotype)<-"counts"
disease_phenotype$diseases<-rownames(disease_phenotype)
disease_phenotype<-disease_phenotype[order(disease_phenotype$counts,decreasing = TRUE),]
rownames(disease_phenotype)<-NULL
disease_phenotype<-disease_phenotype|>relocate(diseases, .before = 1)
write.csv(disease_phenotype,"datasets/Phenotype_counts.csv")
