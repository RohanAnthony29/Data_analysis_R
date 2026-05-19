source(file.path("R", "00_project_setup.R"))

dataset_url <- "https://archive.ics.uci.edu/static/public/296/diabetes+130-us+hospitals+for+years+1999-2008.zip"
zip_path <- file.path(root, "diabetes_130_us_hospitals.zip")

if (!file.exists(zip_path)) {
  download.file(dataset_url, destfile = zip_path, mode = "wb")
}

unzip(zip_path, exdir = file.path(root, "data", "raw"))

cat("Downloaded and extracted UCI Diabetes 130-US hospitals dataset.\n")
