# Quantifiable Assessment Of Gut Microbiome <img src="gut_microbiome_logo.png" alt="Gut Microbiome Logo" width="100" height="100"/>

## In this project entitled “Quantifiable Assessment of Gut Microbiome,” a comprehensive approach was undertaken to develop and evaluate microbiome health indices using the curated MetagenomicData resource.

## Leveraging an automated data processing pipeline, key health-related indices were systematically computed to quantify microbial dysbiosis and overall gut health status. To interpret the contributions of these indices to disease prediction models, advanced explainable artificial intelligence techniques, namely LIME and SHAP, were applied.

## Directory Structure

The project is organized as follows:

### 1. `METHODOLOGY/`

*Description of the methodology, approaches used, and detailed workflows.*

-   **Subfolders:**
    -   CuratedMetagenomicDatabase

    -   DATA

    -   HACK_Code_Analysis

    -   Health_indices_pipeline

    -   LIME AND SHAP

    -   Mlxtrend and Learning Curve

    -   Q2PD

    -   ROC curve

## Subfolders

### 1. CuratedMetagenomicDatabase

-   **Description:**\
    Contains curated gut microbial datasets used for analysis.

-   **Scripts:**

    -   batch_processing_score_data.R:

        -   it can eaily calculate the health indices of large taxonomic files by dividing into chucks.
        -   Then, compile it into one csv output file.

    -   disease_ratio_each_study.R:

        -   finds the study wise disease sample count data from metadata.
        -   give output in csv file.

    -   extraction_from_curated_metagenomic_datasets.R:

        -   extract all gut microbiome data by taking only stool samples from adult (age\>18).
        -   give output in csv format.

    -   Phenotype_counts_process.R:

        -   filter sample data based on phenotypic disease wise sample count
        -   give output in csv format

    -   plot_study_wise_data.R:

        -   plots study-wise data stacked bar graph.

### 2. DATA

-   **Description:**\
    Primary datasets, including phenotype data, raw counts, metadata, and curated scores.

-   **Inputs:**\
    Raw data files, phenotype tables, sample metadata.

-   **How to Run:**\
    Data cleaning and preprocessing scripts.\
    Example command:

### 2. `PPT/`

*Presentation materials related to the project.*

-   **CANVA LINK**
    -   Contains the Link to the Presentation

------------------------------------------------------------------------

### 3. `README.md`

*This file. Explains project and folder contents.*

------------------------------------------------------------------------

### 4. `REPORT/`

*Reports and documentation generated during the project.*

-   **Documents:**
    -   Quantifiable Assessment Of Gut Microbiome.pdf
    -   Quantifiable Assessment Of Gut Microbiome.docx
-   **Purpose:**
    -   Comprehensive progress report includes Introduction, Methodology, Results and References.

### 5. `RESEARCH PAPERS/`

*Collection research papers or publications relevant to the project.*

-   **Papers:**
    -   Contains all the relevant research papers related to Gut Microbiome.

------------------------------------------------------------------------

### 6. `RESULTS/`

*Contains result files and data outputs from analysis.*

-   **Data files:**
    -   Contains all the plots and pdfs of the results

------------------------------------------------------------------------

## Contact & Support

For questions, issues, or collaboration, please contact:\
- Harshil Walia - Email: [harshil21walia\@gmail.com](mailto:harshil21walia@gmail.com){.email}\
- GitHub: [Harshilwalia777](https://github.com/Harshilwalia777)

------------------------------------------------------------------------

## License

Specify the license terms if applicable.

------------------------------------------------------------------------

*This README was generated to provide clear guidance for users and collaborators. Fill in details in each section to ensure completeness and clarity.*

---
*Last updated: 2025-08-24 23:19:28*  
Automated update to README.md file.
---

---
*Last updated: 2025-08-25 11:47:53*  
Automated update to README.md file.

