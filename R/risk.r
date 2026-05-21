risk <- function(file_path, column_name, output_dir = NULL) {
  # Define the inbuilt risk mapping
  risk_mapping <- list(
    "value == 6" = "low_risk",
    "value == 7 || value == 8" = "intermediate_risk",
    "value > 8" = "high_risk"
  )
  
  # Read the input CSV file
  df <- read.csv(file_path)
  
  # Create a new column for risk category
  risk_column <- "risk_category"
  df[[risk_column]] <- NA
  
  # Assign risk categories dynamically based on the inbuilt risk mapping
  for (i in 1:nrow(df)) {
    value <- df[[column_name]][i]
    category <- NA  # Default category if no match is found
    
    # Check each condition in the inbuilt risk mapping
    for (condition in names(risk_mapping)) {
      if (eval(parse(text = gsub("value", as.character(value), condition)))) {
        category <- risk_mapping[[condition]]
        break
      }
    }
    
    # Assign the determined category
    df[[risk_column]][i] <- category
  }
  
  # Generate output file path with timestamp
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  output_dir <- ifelse(is.null(output_dir), dirname(file_path), output_dir)
  output_file_name <- sub("\\.csv$", paste0("_with_risk_categories_", timestamp, ".csv"), basename(file_path))
  output_file_path <- file.path(output_dir, output_file_name)
  
  # Write the updated DataFrame to the new CSV file
  write.csv(df, file = output_file_path, row.names = FALSE)
  
  # Return the risk categories as lists (optional)
  categorized_samples <- lapply(unique(df[[risk_column]]), function(category) {
    df[df[[risk_column]] == category, "sample"]
  })
  
  names(categorized_samples) <- unique(df[[risk_column]])
  return(categorized_samples)
}
