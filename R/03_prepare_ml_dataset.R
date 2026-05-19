source(file.path("R", "00_project_setup.R"))

raw <- read.csv(paths$raw, stringsAsFactors = FALSE, na.strings = c("?", "", "NULL"))
raw[] <- lapply(raw, missing_as_na)

discharge_exclusions <- c(11, 13, 14, 19, 20, 21)
ml <- raw[!(raw$discharge_disposition_id %in% discharge_exclusions), ]

ml$readmitted_30 <- as.integer(ml$readmitted == "<30")
ml$readmitted_any <- as.integer(ml$readmitted %in% c("<30", ">30"))
ml$age_midpoint <- as.numeric(sub("\\[(\\d+)-.*", "\\1", ml$age)) + 5

medication_cols <- c(
  "metformin", "repaglinide", "nateglinide", "chlorpropamide", "glimepiride",
  "acetohexamide", "glipizide", "glyburide", "tolbutamide", "pioglitazone",
  "rosiglitazone", "acarbose", "miglitol", "troglitazone", "tolazamide",
  "examide", "citoglipton", "insulin", "glyburide.metformin",
  "glipizide.metformin", "glimepiride.pioglitazone", "metformin.rosiglitazone",
  "metformin.pioglitazone"
)
medication_cols <- medication_cols[medication_cols %in% names(ml)]

ml$num_active_meds <- rowSums(ml[medication_cols] != "No", na.rm = TRUE)
ml$prior_utilization_count <- ml$number_outpatient + ml$number_emergency + ml$number_inpatient
ml$had_prior_inpatient <- as.integer(ml$number_inpatient > 0)
ml$had_prior_emergency <- as.integer(ml$number_emergency > 0)
ml$changed_diabetes_med <- as.integer(ml$change == "Ch")
ml$on_diabetes_med <- as.integer(ml$diabetesMed == "Yes")
ml$a1c_tested <- as.integer(!is.na(ml$A1Cresult) & ml$A1Cresult != "None")
ml$glucose_tested <- as.integer(!is.na(ml$max_glu_serum) & ml$max_glu_serum != "None")

feature_cols <- c(
  "readmitted_30", "readmitted_any", "encounter_id", "patient_nbr",
  "race", "gender", "age", "age_midpoint", "admission_type_id",
  "discharge_disposition_id", "admission_source_id", "time_in_hospital",
  "medical_specialty", "num_lab_procedures", "num_procedures",
  "num_medications", "number_outpatient", "number_emergency",
  "number_inpatient", "prior_utilization_count", "had_prior_inpatient",
  "had_prior_emergency", "diag_1", "diag_2", "diag_3", "number_diagnoses",
  "max_glu_serum", "A1Cresult", "a1c_tested", "glucose_tested",
  "num_active_meds", "changed_diabetes_med", "on_diabetes_med"
)
feature_cols <- feature_cols[feature_cols %in% names(ml)]
ml_features <- ml[, feature_cols]

set.seed(20260519)
patient_ids <- unique(ml_features$patient_nbr)
train_patients <- sample(patient_ids, size = floor(0.8 * length(patient_ids)))
ml_features$split <- ifelse(ml_features$patient_nbr %in% train_patients, "train", "test")

write_table(ml_features, file.path(paths$processed_dir, "diabetes_readmission_ml.csv"))
saveRDS(ml_features, file.path(paths$processed_dir, "diabetes_readmission_ml.rds"))

data_dictionary <- data.frame(
  variable = names(ml_features),
  role = ifelse(names(ml_features) %in% c("readmitted_30", "readmitted_any"), "target", "feature"),
  type = vapply(ml_features, function(x) class(x)[1], character(1)),
  missing_share = round(vapply(ml_features, function(x) mean(is.na(x)), numeric(1)), 4),
  stringsAsFactors = FALSE
)
write_table(data_dictionary, file.path(paths$reports_dir, "ml_data_dictionary.csv"))

cat("Model-ready data written to data/processed/.\n")
