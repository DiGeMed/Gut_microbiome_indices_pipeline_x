library(curatedMetagenomicData)
library(SummarizedExperiment)

# Load and merge metagenomic data
Study_HMP_AB_M <- curatedMetagenomicData("HMP_2019_ibdmdb.relative+", dryrun = FALSE) %>% mergeData()
Study_HMP_Path_AB <- curatedMetagenomicData("HMP_2019_ibdmdb.pathway_abundance", dryrun = FALSE) %>% mergeData()

# Extract assay data
df_AB <- assay(Study_HMP_AB_M)
df_path_AB <- assay(Study_HMP_Path_AB)

# Clean rownames of df_AB
rownames(df_AB) <- gsub("s__", "", gsub("^.+\\|s__", "s__", rownames(df_AB)))

# Write pathway abundance assay data to file
write.table(df_path_AB, file = "./data/pathway_all.tsv", sep = "\t", quote = FALSE, row.names = TRUE, col.names = TRUE)

library(reticulate)

# Try to get Python config automatically
pyconf <- tryCatch(py_config(), error = function(e) NULL)

if (is.null(pyconf)) {
  stop("Python not found. Please install Python and configure reticulate.")
} else {
  python_path <- pyconf$python
  message("Using Python at: ", python_path)
}

# Check if humann package is installed
humann_installed <- py_module_available("humann.tools")

if (!humann_installed) {
  message("`humann` package not found in this Python environment. Installing it now...")
  # Install humann package using bioconda channel requires conda environment setup
  # Option 1: If you have conda setup via reticulate, use:
  # py_install("humann", method = "conda", channel = "bioconda", envname = pyconf$libpython)
  
  # Option 2: Use pip install (if available)
  py_install("humann", pip = TRUE)
  
  # Confirm installation
  if (!py_module_available("humann.tools")) {
    stop("Failed to install 'humann' package. Please install it manually.")
  }
  message("`humann` package installed successfully.")
} else {
  message("`humann` package is already installed.")
}

# Set relative paths for your files
input_file <- file.path("data", "pathway_all.tsv")
output_dir <- file.path("data", "unstratified_and_stratified_pathways")

if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

# Compose arguments for Python script
python_script <- "split_stratified_table.py"

args <- c(python_script, input_file, "-o", output_dir)

# Run python script using reticulate system call
system2(python_path, args = args)



# ================================
# Save Abundance Data to TXT
# ================================

abundance_out <- "data/q2pd_inputs/AB_output.txt"

# Convert matrix to data.frame explicitly
df_AB <- as.data.frame(df_AB)

# Add OTU ID column from row names
df_AB[, "#OTU ID"] <- rownames(df_AB)

# Remove row names (to avoid duplication)
rownames(df_AB) <- NULL

# Reorder columns to put #OTU ID first
df_AB <- df_AB[, c(ncol(df_AB), 1:(ncol(df_AB)-1))]

# Now write to file
fwrite(df_AB, abundance_out, sep = "\t", quote = FALSE, row.names = FALSE, col.names = TRUE)





# Define file paths
strat_file_in <- "data/unstratified_and_stratified_pathways/pathway_all_stratified.tsv"
unstrat_file_in <- "data/unstratified_and_stratified_pathways/pathway_all_unstratified.tsv"

strat_file_out <- "data/unstratified_and_stratified_pathways/pathway_all_stratified.txt"
unstrat_file_out <- "data/unstratified_and_stratified_pathways/pathway_all_unstratified.txt"

# Read the files, treating first column as row names
strat <- read.delim(strat_file_in, row.names = 1, check.names = FALSE)
unstrat <- read.delim(unstrat_file_in, row.names = 1, check.names = FALSE)

# Convert row names to a column named "#OTU ID"
strat <- cbind(`#OTU ID` = rownames(strat), strat)
rownames(strat) <- NULL

unstrat <- cbind(`#OTU ID` = rownames(unstrat), unstrat)
rownames(unstrat) <- NULL

# Write tab-delimited txt files with no quotes and with column names
write.table(strat, strat_file_out, sep = "\t", quote = FALSE, row.names = FALSE, col.names = TRUE)
write.table(unstrat, unstrat_file_out, sep = "\t", quote = FALSE, row.names = FALSE, col.names = TRUE)
# Define original output paths
strat_file_out <- "data/unstratified_and_stratified_pathways/pathway_all_stratified.txt"
unstrat_file_out <- "data/unstratified_and_stratified_pathways/pathway_all_unstratified.txt"

# Define new destination directory and new paths
dest_dir <- "data/q2pd_inputs"
if (!dir.exists(dest_dir)) {
  dir.create(dest_dir, recursive = TRUE)
}

strat_file_new <- file.path(dest_dir, "pathway_all_stratified.txt")
unstrat_file_new <- file.path(dest_dir, "pathway_all_unstratified.txt")

# Move files
file.rename(strat_file_out, strat_file_new)
file.rename(unstrat_file_out, unstrat_file_new)
