recurrent_data <- function(x, risk_level, cnv_data_file, threshold = 2) {
  # Read CNV data
  cnv_data <- read.table(cnv_data_file, header = TRUE)
  
  # Subset sample IDs in CNV data to the first 12 characters and replace "-" with "."
  cnv_data$Sample <- gsub("-", ".", substr(cnv_data$Sample, 1, 12))
  
  # Check if there's a match between the subsetted sample IDs and the risk level
  matching_samples <- cnv_data$Sample %in% substr(x[[risk_level]], 1, 12)
  
  # Filter CNV data for the matching sample IDs
  sample_cnv_data <- cnv_data[matching_samples, ]
  
  # Check if any matching sample IDs were found
  if (nrow(sample_cnv_data) == 0) {
    stop("No matching sample found in CNV data.")
  }
  
  # Calculate recurrent CNVs
  cnv_counts <- table(paste(sample_cnv_data$Chromosome, sample_cnv_data$Start, sample_cnv_data$End))
  recurrent_cnvs <- names(cnv_counts)[cnv_counts >= threshold]
  
  # Subset the CNV data for recurrent CNVs
  recurrent_data <- sample_cnv_data[
    paste(sample_cnv_data$Chromosome, sample_cnv_data$Start, sample_cnv_data$End) %in% recurrent_cnvs,
    c("Sample", "Chromosome", "Start", "End", "Num_Probes", "Segment_Mean")
  ]
  
  # Generate filename based on current date and time
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  output_dir <- file.path(getwd(), "recurrent_cnv", timestamp)  # Output directory path
  if (!file.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)  # Create directory if it doesn't exist
  }
  
  output_file <- file.path(output_dir, paste("recurrent_cnvs_", risk_level, ".csv", sep = ""))
  
  # Write recurrent CNVs to CSV file
  write.csv(recurrent_data, file = output_file, row.names = FALSE)
  
  message <- paste("Recurrent CNVs for", risk_level, "samples saved to CSV file:", output_file)
  print(message)
  
  return(output_file)
}
