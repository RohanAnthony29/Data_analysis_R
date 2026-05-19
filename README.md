# EMR Readmission Analysis in R

This project analyzes an electronic medical record style dataset for future machine learning work. It uses the public UCI Diabetes 130-US hospitals dataset, a de-identified clinical dataset with 101,766 hospital encounters from 130 US hospitals and integrated delivery networks between 1999 and 2008.

The main modeling target is whether a patient encounter resulted in readmission within 30 days.

## Dataset

Source: [UCI Diabetes 130-US hospitals for years 1999-2008](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008)

Downloaded file:

- `data/raw/diabetic_data.csv`
- `data/raw/IDS_mapping.csv`

The dataset includes demographics, admission/discharge codes, time in hospital, lab/procedure/medication counts, diagnosis codes, HbA1c and glucose testing results, diabetes medication changes, and readmission status.

## Project Structure

```text
emr-readmission-r-project/
  R/
    00_project_setup.R
    01_download_data.R
    02_exploratory_analysis.R
    03_prepare_ml_dataset.R
    04_baseline_model.R
  data/
    raw/
    processed/
  figures/
  reports/
  run_all.R
```

## How To Run

Install R, open `emr-readmission-r-project.Rproj` in RStudio, then run:

```r
source("run_all.R")
```

If the raw data is missing, run:

```r
source("R/01_download_data.R")
```

## Outputs

Exploratory analysis:

- `reports/readmission_distribution.csv`
- `reports/missingness_summary.csv`
- `reports/age_readmission_rates.csv`
- `reports/utilization_summary.csv`
- `figures/readmission_distribution.png`
- `figures/top_missing_variables.png`

Machine learning preparation:

- `data/processed/diabetes_readmission_ml.csv`
- `data/processed/diabetes_readmission_ml.rds`
- `reports/ml_data_dictionary.csv`

Baseline model:

- `data/processed/baseline_logistic_model.rds`
- `reports/baseline_model_metrics.csv`

## Suggested Next ML Steps

1. Convert diagnosis codes into grouped ICD categories.
2. Add one-hot encoding or recipes for categorical predictors.
3. Compare logistic regression, random forest, XGBoost, and regularized models.
4. Tune the decision threshold because 30-day readmission is imbalanced.
5. Evaluate ROC AUC, PR AUC, sensitivity, specificity, and calibration.
6. Check leakage risks around discharge disposition and post-encounter fields before final modeling.
