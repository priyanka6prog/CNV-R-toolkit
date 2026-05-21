classify_grade <- function(file_path, column_name, output_dir = NULL) {
  # Define the inbuilt grade grouping logic
  grade_mapping <- list(
    "value <= 6" = "Grade 1",
    "value == 7" = "Grade 2/3",
    "value == 8" = "Grade 4",
    "value > 8" = "Grade 5"
  )
  
  # Read the input CSV file
  df <- read.csv(file_path)
  
  # Create a new column for grade classification
  grade_column <- "grade_group"
  df[[grade_column]] <- NA
  
  # Assign grade groups dynamically based on the inbuilt grade mapping
  for (i in 1:nrow(df)) {
    value <- df[[column_name]][i]
    grade <- NA  # Default grade if no match is found
    
    # Check each condition in the inbuilt grade mapping
    for (condition in names(grade_mapping)) {
      if (eval(parse(text = gsub("value", as.character(value), condition)))) {
        grade <- grade_mapping[[condition]]
        break
      }
    }
    
    # Assign the determined grade
    df[[grade_column]][i] <- grade
  }
  
  # Generate output file path with timestamp
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")
  output_dir <- ifelse(is.null(output_dir), dirname(file_path), output_dir)
  output_file_name <- sub("\\.csv$", paste0("_with_grade_groups_", timestamp, ".csv"), basename(file_path))
  output_file_path <- file.path(output_dir, output_file_name)
  
  # Write the updated DataFrame to the new CSV file
  write.csv(df, file = output_file_path, row.names = FALSE)
  
  # Return the grade groups as lists (optional)
  grouped_samples <- lapply(unique(df[[grade_column]]), function(group) {
    df[df[[grade_column]] == group, "sample"]
  })
  
  names(grouped_samples) <- unique(df[[grade_column]])
  return(grouped_samples)
}
