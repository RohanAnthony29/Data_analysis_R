scripts <- c(
  "R/02_exploratory_analysis.R",
  "R/03_prepare_ml_dataset.R",
  "R/04_baseline_model.R"
)

for (script in scripts) {
  message("Running ", script)
  source(script)
}
