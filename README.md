# CNV-R-toolkit

A modular and reproducible R-based toolkit for Copy Number Variation (CNV) analysis, designed for structured genomic data processing and downstream interpretation in cancer genomics and precision medicine. This toolkit was validated using a prostate cancer dataset.

---

## Overview

CNV-R-toolkit is a function-driven bioinformatics framework that enables end-to-end analysis of Copy Number Variation data. It is designed to ensure **reproducibility, modularity, and transparency** in genomic data analysis.

The toolkit separates core analytical functions, workflow execution, and documentation to support scalable and interpretable CNV analysis.

---

## Key Features

- CNV data preprocessing and quality control  
- Noise filtering and signal refinement  
- Normalization of CNV profiles across samples  
- Modular R-based function architecture  
- Standardized input/output formats for all functions  
- End-to-end reproducible CNV analysis workflow  
- Structured documentation for all computational steps  

---

## Workflow Description

The CNV analysis pipeline is executed in the following structured steps:

---

## 🔹 Function 1: Grade Grouping

**Description:**  
This function splits the dataset based on **Gleason grade values**.

**Input:**  
- Sample file containing a column named **"gleason"**

**Output:**  
- A **list split into 5 Gleason grades**

---

## 🔹 Function 2: Risk Grouping

**Description:**  
This function classifies samples into risk groups based on Gleason score.

**Input:**  
- Sample file containing the **Gleason score column**

**Output:**  
- A **CSV file containing samples grouped into low, intermediate, and high risk categories**

---

## 🔹 Function 3: Aberration Detection

**Description:**  
Identifies samples where **CNV aberrations** have occurred using effect size thresholds.

**Input:**  
- CNV data file  
- Effect size threshold

**Output:**  
- A **list of aberrated samples**

---

## 🔹 Function 4: Recurrent Analysis

**Description:**  
Identifies recurrent CNV events within specific risk groups.

**Input:**  
- Risk-grouped samples  
- Risk level  
- CNV data file  
- Recurrence threshold

**Output:**  
- A **CSV file containing recurrent samples for each risk group**

---

## 🔹 Function 5: Annotation Function

**Description:**  
Maps CNV regions to genes and performs genomic annotation.

**Input:**  
- Gene file  
- Aberration output file

**Output:**  
- A **CSV file containing annotated CNV samples**

---

## 🔹 Function 6: CNV Matrix Generation

**Description:**  
Generates a CNV matrix using gene-level and sample-level segment mean values.

**Input:**  
- CSV file containing:
  - Sample ID  
  - Gene name  
  - Segment mean values  

**Output:**  
- A **CNV matrix (CSV file) with genes × samples representation**

---

## 🔹 Function 7: Correlation Analysis

**Description:**  
Computes correlation between CNV and RNA expression data.

**Input:**  
- CNV dataset  
- RNA-seq dataset  

**Output:**  
- **Three CSV files:**
  - Full correlation matrix  
  - High correlation dataset (**> 0.8**)  
  - Low correlation dataset (**< 0.05**)

---

## Scientific Purpose

This toolkit was developed to provide a reproducible and modular computational framework for Copy Number Variation analysis. 
It supports cancer genomics research and precision medicine by enabling systematic interpretation of genomic alterations.

---

## Key Improvements in This Version

- Standardised function-level documentation  
- Clear separation of input and output definitions  
- Structured workflow breakdown  
- Improved reproducibility and interpretability  

---
