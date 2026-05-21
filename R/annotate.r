#annotate_generalized

annotate_CNV <- function(genes_file, risk_file, output_dir = ".", seqnames_field_genes = "Chr", 
                         start_field_genes = "Start", end_field_genes = "End", gene_symbol_field = "GeneSymbol",
                         seqnames_field_risk = "Chromosome", start_field_risk = "Start", end_field_risk = "End",
                         sample_field = "Sample", segment_mean_field = "Segment_Mean") {
  
  # Load the gene data (CSV format) and risk data (CSV format)
  Genes <- read.csv(genes_file)
  RecCNV <- read.csv(risk_file)
  
  # Check column names for verification
  print(colnames(Genes))  # Validate the gene file has the expected columns
  print(colnames(RecCNV))  # Validate the recurrent CNV file has the expected columns
  
  # Select relevant columns from the risk file dynamically
  sCNV <- RecCNV[, c(sample_field, seqnames_field_risk, start_field_risk, end_field_risk, segment_mean_field)]
  
  # Sort CNV data by Chromosome and Start position dynamically
  sCNV <- sCNV[order(sCNV[[start_field_risk]]), ]
  sCNV <- sCNV[order(sCNV[[seqnames_field_risk]]), ]
  
  # Rename columns for standardization and easier handling
  colnames(sCNV) <- c("Sample", "Chr", "Start", "End", "Segment_Mean")
  
  # Prepare the GRanges object for genes dynamically based on the user input
  genes_GR <- makeGRangesFromDataFrame(Genes, 
                                       seqnames.field = seqnames_field_genes, 
                                       start.field = start_field_genes, 
                                       end.field = end_field_genes, 
                                       keep.extra.columns = TRUE)
  
  # Convert CNV data to GRanges
  sCNV_GR <- makeGRangesFromDataFrame(sCNV, 
                                      seqnames.field = "Chr", 
                                      start.field = "Start", 
                                      end.field = "End", 
                                      keep.extra.columns = TRUE)
  
  # Find overlaps between gene regions and CNV regions
  hits <- findOverlaps(genes_GR, sCNV_GR, type = "within")
  
  # Annotate CNV regions with the corresponding gene information dynamically
  sCNV_ann <- cbind(sCNV[subjectHits(hits), ], 
                    Genes[queryHits(hits), c(gene_symbol_field)])
  
  # Rename the gene symbol column to standard "GeneSymbol"
  colnames(sCNV_ann)[ncol(sCNV_ann)] <- "GeneSymbol"
  
  # Select the required columns for output dynamically
  output <- sCNV_ann[, c("Sample", "GeneSymbol", "Segment_Mean", "Chr", "Start", "End")]
  
  # Generate dynamic output file name based on the risk file name and timestamp
  risk_file_name <- tools::file_path_sans_ext(basename(risk_file))  # Get file name without extension
  timestamp <- format(Sys.time(), "%Y%m%d_%H%M%S")                 # Create a timestamp
  output_file <- file.path(output_dir, paste0(risk_file_name, "_annotated_", timestamp, ".csv"))
  
  # Write the annotated data to a CSV file
  write.csv(output, output_file, row.names = FALSE)
  
  return(output)
}
