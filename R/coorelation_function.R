calculate_correlations <- function(cnv_file, rna_file) {
  # Load data
  cnv <- read.csv(cnv_file)
  rna <- read.csv(rna_file)
  
  # Set row names and remove the first column
  rownames(cnv) <- make.names(cnv[, 1], unique = TRUE)
  cnv <- cnv[, -1]  # Remove the first column (assuming it's identifiers)
  rownames(rna) <- rna[, 1]
  rna <- rna[, -1]  # Remove the first column (gene names)
  
  # Subset sample names in RNA to first 12 characters
  colnames(rna) <- substring(colnames(rna), 1, 12)
  
  # Define intersections based on your specific requirements
  sample_intersect <- intersect(colnames(rna), rownames(cnv))
  genes_intersect <- intersect(rownames(rna), colnames(cnv))
  
  # Subset CNV and RNA by the intersecting samples and genes
  cnv.subset <- cnv[sample_intersect, genes_intersect, drop = FALSE]
  rna.subset <- rna[genes_intersect, sample_intersect, drop = FALSE]
  
  # Convert to numeric data frames, keeping gene names
  cnv.subset <- as.data.frame(lapply(cnv.subset, function(x) as.numeric(as.character(x))), row.names = rownames(cnv.subset))
  rna.subset <- as.data.frame(lapply(rna.subset, function(x) as.numeric(as.character(x))), row.names = rownames(rna.subset))
  
  # Log-transform RNA data and handle -Inf values resulting from log2(0)
  rna.subset <- log2(rna.subset)
  rna.subset <- as.data.frame(apply(rna.subset, 2, function(x) { x[is.infinite(x)] <- 0; return(x) }))
  
  # Initialize vectors for storing correlation results
  cor_val <- numeric()
  p.value <- numeric()
  gene <- character()
  
  # Find the intersection of genes between RNA and CNV subsets
  common_genes <- intersect(rownames(rna.subset), colnames(cnv.subset))
  cat("Common genes found:", common_genes, "\n\n")  # Print the intersecting genes
  
  # Loop through each gene in the intersection
  for (i in common_genes) {
    # Extract values for gene `i` across all samples in RNA and CNV data
    R <- as.numeric(unlist(rna.subset[i, ]))  # Ensure R is a numeric vector
    C <- as.numeric(unlist(cnv.subset[, i]))  # Ensure C is a numeric vector
    
    # Print extracted values
    cat("Processing Gene:", i, "\n")
    cat("R (RNA) values:", R, "\n")
    cat("C (CNV) values:", C, "\n")
    
    # Check if lengths match and values are numeric
    if (length(R) == length(C) && length(R) > 0) {
      # Perform Pearson correlation, ignoring NA values
      cor_test_result <- tryCatch({
        cor.test(R, C, method = "pearson", use = "complete.obs")
      }, error = function(e) {
        cat("Error calculating correlation for gene", i, ":", e$message, "\n")
        return(NULL)
      })
      
      if (!is.null(cor_test_result)) {
        # Store results if the correlation test was successful
        gene <- c(gene, i)
        cor_val <- c(cor_val, cor_test_result$estimate)
        p.value <- c(p.value, cor_test_result$p.value)
        
        # Print correlation and p-value for each gene
        cat("Correlation value for gene", i, ":", cor_val[length(cor_val)], "\n")
        cat("P-value for gene", i, ":", p.value[length(p.value)], "\n\n")
      }
    } else {
      # Print a message if lengths don't match
      cat("Skipping gene", i, "due to mismatched lengths or no valid values\n\n")
    }
  }
  
  # Compile results into a data frame and filter for significance
  Grade1_corr <- data.frame(gene = gene, cor_val = cor_val, p.value = p.value)
  Grade1_corr <- na.omit(Grade1_corr)
  grade1_sub <- Grade1_corr[Grade1_corr$p.value < 0.05, ]
  grade1_final <- grade1_sub[grade1_sub$cor_val > 0.8, ]
  
  # Write results to CSV
  write.csv(Grade1_corr, "Grade1_corr.csv", row.names = FALSE)
  write.csv(grade1_sub, "Grade1_sub.csv", row.names = FALSE)
  write.csv(grade1_final, "Grade1_final.csv", row.names = FALSE)
  
  return(list(
    Grade1_corr = Grade1_corr,
    grade1_sub = grade1_sub,
    grade1_final = grade1_final
  ))
}

# Example usage
# results <- calculate_correlations("cnv_matrix1.csv", "rna_grade1.csv")
