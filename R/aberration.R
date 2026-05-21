aberration <- function(cnv_data_file,effect_size=0.3) {
  cnvMatrix <- read.table(cnv_data_file, sep = "", header = TRUE, fill = TRUE)
  cnvMatrix$Label <- ifelse(cnvMatrix$Segment_Mean < -1*effect_size, "Loss",
                            ifelse(cnvMatrix$Segment_Mean > effect_size, "Gain", NA))
  # Remove rows with NA values
  cnvMatrix <- cnvMatrix[complete.cases(cnvMatrix), ]
  subMatrix <- cnvMatrix[, c("Chromosome", "Start", "End", "Num_Probes", "Segment_Mean", "Sample")]
  subMatrix$Aberration <- ifelse(cnvMatrix$Label == "Gain", "Gain", "Loss")
  subMatrix$Aberration_Code <- ifelse(subMatrix$Aberration == "Gain", 1, 0)
  subMatrix$Chromosome <- as.integer(subMatrix$Chromosome)
  # Remove rows with NA values from the submatrix
  subMatrix <- subMatrix[complete.cases(subMatrix), ]
  # Initialize an empty list to store submatrices
  chromosome_lists <- list()
  # Loop through unique chromosome values
  for (chromosome in unique(subMatrix$Chromosome)) {
    # Subset the data for the current chromosome
    chromosome_data <- subMatrix[subMatrix$Chromosome == chromosome, ]
    # Append the subset to the list
    chromosome_lists[[as.character(chromosome)]] <- chromosome_data
  }
  return(chromosome_lists)
}
