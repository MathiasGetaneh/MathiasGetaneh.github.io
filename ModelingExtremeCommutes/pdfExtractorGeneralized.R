#This code is only needed for years up to 2012.
#Extracts the necessary Place of Work code files out of PDF files.
pdfExtractor = function(year) {
  # Install pdftools if not already installed
  if (!requireNamespace("pdftools", quietly = TRUE)) {
    install.packages("pdftools")
  }
  
  library(pdftools)
  
  # 1. Path to your PDF Portfolio
  portfolio_pdf <- paste0("data/ACSPUMS", year, "CodeLists.pdf")
  
  # 2. List all embedded attachments in the PDF portfolio
  attachments <- pdf_attachments(portfolio_pdf)
  print(attachments)
  
  # 3. Search and save "Place of Work PUMA.pdf"
  target_filename <- "Place of Work PUMA.xls"
  
  #My addition: I want this file saved in a specific location as a specific file.
  written_filename <- paste0("data/Place_Of_Work_PUMA", year, ".xls")
  #Special filename for 2012
  if (year == 2012) {
    target_filename <- "Place of work PUMA 2012.xlsx"
    written_filename <- paste0(written_filename, "x")
  }
  
  for (att in attachments) {
    if (att$name == target_filename) {
      # Write embedded raw bytes to a standalone PDF file
      writeBin(att$data, written_filename)
      #writeBin(att$data, "Place_of_Work_PUMA.pdf")
      cat("Successfully extracted and saved 'Place_of_Work_PUMA.pdf'!\n")
      break
    }
  }
}
#years = c(2006:2012)
for (i in 1:length(years)) {
  pdfExtractor(years[i])
}
