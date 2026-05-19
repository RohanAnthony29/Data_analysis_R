source(file.path("R", "00_project_setup.R"))

ml_path <- file.path(paths$processed_dir, "diabetes_readmission_ml.csv")
if (!file.exists(ml_path)) {
  stop("Run R/03_prepare_ml_dataset.R before fitting the baseline model.")
}

ml <- read.csv(ml_path, stringsAsFactors = TRUE)

model_columns <- c(
  "readmitted_30", "split", "age_midpoint", "time_in_hospital",
  "num_lab_procedures", "num_procedures", "num_medications",
  "number_outpatient", "number_emergency", "number_inpatient",
  "prior_utilization_count", "had_prior_inpatient", "had_prior_emergency",
  "number_diagnoses", "a1c_tested", "glucose_tested", "num_active_meds",
  "changed_diabetes_med", "on_diabetes_med", "race", "gender", "A1Cresult",
  "max_glu_serum"
)
model_columns <- model_columns[model_columns %in% names(ml)]
model_data <- ml[, model_columns]
model_data <- na.omit(model_data)

train <- model_data[model_data$split == "train", ]
test <- model_data[model_data$split == "test", ]

fit <- glm(
  readmitted_30 ~ . - split,
  data = train,
  family = binomial()
)

test$predicted_probability <- predict(fit, newdata = test, type = "response")
test$predicted_class <- as.integer(test$predicted_probability >= 0.5)

accuracy <- mean(test$predicted_class == test$readmitted_30)
sensitivity <- safe_rate(test$predicted_class[test$readmitted_30 == 1] == 1)
specificity <- safe_rate(test$predicted_class[test$readmitted_30 == 0] == 0)

metrics <- data.frame(
  metric = c("accuracy", "sensitivity", "specificity", "test_rows", "positive_rate"),
  value = c(
    round(accuracy, 4),
    round(sensitivity, 4),
    round(specificity, 4),
    nrow(test),
    round(mean(test$readmitted_30), 4)
  )
)

write_table(metrics, file.path(paths$reports_dir, "baseline_model_metrics.csv"))
saveRDS(fit, file.path(paths$processed_dir, "baseline_logistic_model.rds"))

cat("Baseline logistic regression complete. Metrics written to reports/baseline_model_metrics.csv.\n")
