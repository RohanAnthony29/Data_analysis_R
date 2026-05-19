source(file.path("R", "00_project_setup.R"))

raw <- read.csv(paths$raw, stringsAsFactors = FALSE, na.strings = c("?", "", "NULL"))

row_count <- nrow(raw)
patient_count <- length(unique(raw$patient_nbr))
encounter_count <- length(unique(raw$encounter_id))
readmission_distribution <- as.data.frame(table(raw$readmitted), stringsAsFactors = FALSE)
names(readmission_distribution) <- c("readmitted", "encounters")
readmission_distribution$share <- round(readmission_distribution$encounters / row_count, 4)

missing_summary <- data.frame(
  variable = names(raw),
  missing_count = vapply(raw, function(x) sum(is.na(x) | x == "?"), integer(1)),
  stringsAsFactors = FALSE
)
missing_summary$missing_share <- round(missing_summary$missing_count / row_count, 4)
missing_summary <- missing_summary[order(-missing_summary$missing_share), ]

age_readmission <- aggregate(
  list(readmitted_30_rate = raw$readmitted == "<30"),
  by = list(age = raw$age),
  FUN = mean
)
age_readmission$readmitted_30_rate <- round(age_readmission$readmitted_30_rate, 4)

utilization_summary <- data.frame(
  metric = c(
    "rows",
    "unique_patients",
    "unique_encounters",
    "readmitted_within_30_days_rate",
    "any_prior_inpatient_rate",
    "any_prior_emergency_rate",
    "median_time_in_hospital",
    "median_medications"
  ),
  value = c(
    row_count,
    patient_count,
    encounter_count,
    round(mean(raw$readmitted == "<30"), 4),
    round(mean(raw$number_inpatient > 0), 4),
    round(mean(raw$number_emergency > 0), 4),
    median(raw$time_in_hospital, na.rm = TRUE),
    median(raw$num_medications, na.rm = TRUE)
  )
)

write_table(readmission_distribution, file.path(paths$reports_dir, "readmission_distribution.csv"))
write_table(missing_summary, file.path(paths$reports_dir, "missingness_summary.csv"))
write_table(age_readmission, file.path(paths$reports_dir, "age_readmission_rates.csv"))
write_table(utilization_summary, file.path(paths$reports_dir, "utilization_summary.csv"))

png(file.path(paths$figures_dir, "readmission_distribution.png"), width = 900, height = 600)
barplot(
  readmission_distribution$encounters,
  names.arg = readmission_distribution$readmitted,
  col = c("#4C78A8", "#F58518", "#54A24B"),
  main = "Readmission Outcome Distribution",
  xlab = "Readmission category",
  ylab = "Encounter count"
)
dev.off()

png(file.path(paths$figures_dir, "top_missing_variables.png"), width = 900, height = 600)
top_missing <- head(missing_summary[missing_summary$missing_count > 0, ], 12)
barplot(
  rev(top_missing$missing_share),
  names.arg = rev(top_missing$variable),
  horiz = TRUE,
  las = 1,
  col = "#E45756",
  main = "Top Missing Variables",
  xlab = "Missing share"
)
dev.off()

cat("EDA reports written to reports/ and figures/.\n")
