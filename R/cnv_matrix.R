cnv_matrix_csv <- function(input_file) {
  # Load necessary libraries
  library(tidyr)
  library(dplyr)  # Needed for summarizing functions
  
  # Read the input data (CSV format)
  data <- read.csv(input_file, header = TRUE)
  
  # Print column names for inspection
  print(colnames(data))
  # Check if the data loaded correctly
  if (nrow(data) == 0 || ncol(data) == 0) {
    stop("The input file is empty or not correctly formatted.")
  }
  # Summarize duplicate entries by taking the mean of Segment_Mean
  data_summarized <- data %>%
    group_by(Sample, GeneSymbol) %>%
    summarise(Segment_Mean = mean(Segment_Mean)) %>%  # Summarize duplicate Sample-Gene combinations by mean
    ungroup()
  # View the summarized data (optional)
  print("Summarized data before pivot:")
  print(data_summarized)
  # Reshape the data using pivot_wider without filling in NA
  matrix_data <- pivot_wider(data_summarized, 
                             names_from = GeneSymbol, 
                             values_from = Segment_Mean, 
                             id_cols = Sample)
  # View the reshaped data (optional)
  print("Matrix data after pivot:")
  print(matrix_data)
  # Generate a timestamp for the output file
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  output_file <- paste0("cnv_output_matrix_", timestamp, ".csv")
  # Save the reshaped data to a CSV file
  write.csv(matrix_data, file = output_file, row.names = FALSE)
  message("Matrix saved to: ", output_file)
  return(matrix_data)
}
