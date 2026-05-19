project_root <- function() {
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- "--file="
  script_path <- sub(file_arg, "", args[grep(file_arg, args)])

  if (length(script_path) > 0) {
    return(normalizePath(file.path(dirname(script_path), ".."), mustWork = TRUE))
  }

  normalizePath(getwd(), mustWork = TRUE)
}

root <- project_root()

paths <- list(
  raw = file.path(root, "data", "raw", "diabetic_data.csv"),
  ids = file.path(root, "data", "raw", "IDS_mapping.csv"),
  processed_dir = file.path(root, "data", "processed"),
  figures_dir = file.path(root, "figures"),
  reports_dir = file.path(root, "reports")
)

dir.create(paths$processed_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$figures_dir, recursive = TRUE, showWarnings = FALSE)
dir.create(paths$reports_dir, recursive = TRUE, showWarnings = FALSE)

missing_as_na <- function(x) {
  x[x %in% c("?", "", "NULL", "Not Available", "Not Mapped")] <- NA
  x
}

mode_value <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) return(NA_character_)
  names(sort(table(x), decreasing = TRUE))[1]
}

safe_rate <- function(x) {
  if (length(x) == 0) return(NA_real_)
  mean(x, na.rm = TRUE)
}

write_table <- function(x, path) {
  write.csv(x, path, row.names = FALSE, na = "")
  invisible(path)
}
