project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

script_dir <- file.path(
  project, "scripts/03_uncertainty/height_model_sensitivity"
)

table_dir <- file.path(
  project, "results/tables/height_model_sensitivity"
)

log_dir <- file.path(
  project, "results/logs/height_model_sensitivity"
)

stopifnot(
  dir.exists(script_dir),
  dir.exists(table_dir),
  dir.exists(log_dir)
)

# ------------------------------------------------------------
# 1. DEFINE OUTPUTS AND REFUSE OVERWRITING
# ------------------------------------------------------------

output_files <- c(
  "height_model_transferability_summary.csv",
  "height_model_diameter_quantiles.csv",
  "height_model_coefficients.csv",
  "height_model_extrapolated_plot_basal_area.csv",
  "height_model_basal_area_overall.csv",
  "height_model_sensitivity_by_plot.csv",
  "height_model_sensitivity_combined_11_plots.csv",
  "height_model_sensitivity_all_96_plots.csv",
  "height_model_sensitivity_uncertainty_summary.csv",
  "height_model_sensitivity_baseline_validation.csv",
  "height_model_sensitivity_unaffected_plot_validation.csv",
  "height_model_sensitivity_run_metadata.csv"
)

log_file <- file.path(
  log_dir, "height_model_sensitivity_export_log.txt"
)

output_paths <- file.path(table_dir, output_files)

if (any(file.exists(output_paths))) {
  stop(
    "At least one target CSV already exists. ",
    "No existing file will be overwritten."
  )
}

if (file.exists(log_file)) {
  stop(
    "The target log already exists. ",
    "No existing file will be overwritten."
  )
}

# ------------------------------------------------------------
# 2. SOURCE EACH DIAGNOSTIC IN A SEPARATE ENVIRONMENT
# ------------------------------------------------------------

transferability_env <- new.env(parent = globalenv())
basal_area_env <- new.env(parent = globalenv())
sensitivity_env <- new.env(parent = globalenv())

log_output <- character()

log_output <- c(
  log_output,
  "\n========== TRANSFERABILITY AUDIT ==========\n",
  capture.output(
    sys.source(
      file.path(
        script_dir,
        "audit_height_model_transferability.R"
      ),
      envir = transferability_env
    )
  )
)

log_output <- c(
  log_output,
  "\n========== EXTRAPOLATED-TREE BASAL-AREA AUDIT ==========\n",
  capture.output(
    sys.source(
      file.path(
        script_dir,
        "final_extrapolated_tree_basal_area.R"
      ),
      envir = basal_area_env
    )
  )
)

log_output <- c(
  log_output,
  "\n========== SENSITIVITY DIAGNOSTIC ==========\n",
  capture.output(
    sys.source(
      file.path(
        script_dir,
        "complete_remaining_biomass_sensitivity_diagnostics.R"
      ),
      envir = sensitivity_env
    )
  )
)

# ------------------------------------------------------------
# 3. VALIDATE RESULTS BEFORE EXPORT
# ------------------------------------------------------------

stopifnot(
  exists("extrapolation", envir = transferability_env),
  exists("HDmodel_check", envir = transferability_env),
  exists("ba_summary", envir = basal_area_env),
  exists("scenario_results", envir = sensitivity_env),
  exists("baseline_checks", envir = sensitivity_env),
  exists("plot_sensitivity", envir = sensitivity_env),
  exists("combined_results", envir = sensitivity_env),
  exists("all_plot_results", envir = sensitivity_env),
  exists("uncertainty_summary", envir = sensitivity_env),
  exists("unaffected_check", envir = sensitivity_env)
)

baseline_checks <- sensitivity_env$baseline_checks
unaffected_check <- sensitivity_env$unaffected_check
scenario_results <- sensitivity_env$scenario_results

baseline_valid <- all(
  is.finite(baseline_checks$max_absolute_difference) &
    baseline_checks$max_absolute_difference < 1e-8
)

unaffected_valid <- all(
  unaffected_check$maximum_absolute_mean_difference < 1e-8 &
    unaffected_check$maximum_absolute_SD_difference < 1e-8 &
    unaffected_check$maximum_absolute_CI_width_difference < 1e-8
)

scenario_valid <- all(
  vapply(
    scenario_results,
    function(x) nrow(x) == 96L,
    logical(1)
  )
)

stopifnot(
  baseline_valid,
  unaffected_valid,
  scenario_valid,
  nrow(sensitivity_env$plot_sensitivity) == 44L,
  nrow(sensitivity_env$combined_results) == 5L,
  nrow(sensitivity_env$all_plot_results) == 5L,
  nrow(sensitivity_env$uncertainty_summary) == 4L,
  nrow(unaffected_check) == 4L,
  nrow(basal_area_env$ba_summary) == 11L
)

# Additional structural checks
stopifnot(
  sensitivity_env$affected_tree_count == 17L,
  length(sensitivity_env$affected_plots) == 11L,
  nrow(transferability_env$extrapolation) == 3L
)

# ------------------------------------------------------------
# 4. PREPARE TRANSFERABILITY TABLES
# ------------------------------------------------------------

ref_D <- transferability_env$ref_D
study_D <- transferability_env$study_D

quantile_probs <- c(
  0, 0.01, 0.05, 0.25, 0.50,
  0.75, 0.90, 0.95, 0.99, 1
)

reference_quantiles <- quantile(
  ref_D, probs = quantile_probs, na.rm = TRUE
)

study_quantiles <- quantile(
  study_D, probs = quantile_probs, na.rm = TRUE
)

diameter_quantiles <- data.frame(
  probability = quantile_probs,
  percentile = paste0(quantile_probs * 100, "%"),
  reference_NouraguesHD_cm = as.numeric(reference_quantiles),
  study_Western_Ghats_cm = as.numeric(study_quantiles)
)

transferability_summary <- data.frame(
  metric = c(
    "Reference tree count",
    "Study tree count",
    "Reference minimum DBH (cm)",
    "Reference maximum DBH (cm)",
    "Study minimum DBH (cm)",
    "Study maximum DBH (cm)",
    "Trees below reference DBH range",
    "Trees within reference DBH range",
    "Trees above reference DBH range",
    "Percentage above reference DBH range",
    "Height model residual standard error (m)"
  ),
  value = c(
    length(ref_D),
    length(study_D),
    min(ref_D),
    max(ref_D),
    min(study_D),
    max(study_D),
    transferability_env$extrapolation$trees[1],
    transferability_env$extrapolation$trees[2],
    transferability_env$extrapolation$trees[3],
    transferability_env$extrapolation$percentage[3],
    transferability_env$HDmodel_check$RSE
  )
)

model_coefficients <- transferability_env$HDmodel_check$model$m$getPars()

coefficient_table <- data.frame(
  parameter = names(model_coefficients),
  estimate = as.numeric(model_coefficients)
)

# ------------------------------------------------------------
# 5. PREPARE BASAL-AREA SUMMARY
# ------------------------------------------------------------

ba_summary <- basal_area_env$ba_summary

basal_area_overall <- data.frame(
  metric = c(
    "Total retained trees",
    "Extrapolated trees",
    "Total study basal area (m2)",
    "Extrapolated-tree basal area (m2)",
    "Extrapolated-tree share of total basal area (%)",
    "Affected plots",
    "Affected plots with matching biomass records"
  ),
  value = c(
    nrow(basal_area_env$trees),
    nrow(basal_area_env$extrapolated),
    basal_area_env$total_study_ba,
    basal_area_env$total_extrapolated_ba,
    100 * basal_area_env$total_extrapolated_ba /
      basal_area_env$total_study_ba,
    nrow(ba_summary),
    sum(!is.na(ba_summary$AGB_Mg_plot))
  )
)

# ------------------------------------------------------------
# 6. COLLECT SENSITIVITY RESULTS
# ------------------------------------------------------------

plot_sensitivity <- sensitivity_env$plot_sensitivity
combined_results <- sensitivity_env$combined_results
all_plot_results <- sensitivity_env$all_plot_results
uncertainty_summary <- sensitivity_env$uncertainty_summary

# ------------------------------------------------------------
# 7. REPRODUCIBILITY METADATA
# ------------------------------------------------------------

input_files <- c(
  file.path(project, "data/interim/plot_trees_with_wood_density.rds"),
  file.path(project, "data/interim/plot_level_biomass.rds")
)

sha256_file <- function(path) {
  result <- tryCatch(
    system2(
      "certutil",
      args = c(
        "-hashfile",
        shQuote(normalizePath(path, winslash = "\\", mustWork = TRUE)),
        "SHA256"
      ),
      stdout = TRUE,
      stderr = TRUE
    ),
    error = function(e) character()
  )

  hash_line <- grep(
    "^[[:space:]]*[A-Fa-f0-9]{64}[[:space:]]*$",
    result,
    value = TRUE
  )

  if (length(hash_line) == 0L) {
    return(NA_character_)
  }

  toupper(gsub("[[:space:]]", "", hash_line[1]))
}

metadata <- data.frame(
  item = c(
    "Execution timestamp",
    "R version",
    "BIOMASS version",
    "Random seed",
    "Monte Carlo iterations per plot",
    "Height model",
    "Height model weighting",
    "Height model RSE (m)",
    "Reference maximum DBH (cm)",
    "Extrapolated tree count",
    "Affected plot count",
    "Sensitivity scenarios",
    "Baseline validation",
    "Unaffected plot validation",
    "All scenarios contain 96 plots",
    "Tree input SHA-256",
    "Biomass input SHA-256"
  ),
  value = c(
    format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z"),
    R.version.string,
    as.character(utils::packageVersion("BIOMASS")),
    "20261214",
    "1000",
    "Weibull",
    "TRUE",
    as.character(sensitivity_env$height_RSE),
    as.character(sensitivity_env$reference_max_dbh),
    as.character(sensitivity_env$affected_tree_count),
    as.character(length(sensitivity_env$affected_plots)),
    paste(names(sensitivity_env$scenarios), collapse = "; "),
    "PASS",
    "PASS",
    "PASS",
    sha256_file(input_files[1]),
    sha256_file(input_files[2])
  ),
  stringsAsFactors = FALSE
)

# ------------------------------------------------------------
# 8. EXPORT CSV FILES
# ------------------------------------------------------------

export_table <- function(x, filename) {
  path <- file.path(table_dir, filename)

  if (file.exists(path)) {
    stop("Refusing to overwrite: ", path)
  }

  write.csv(
    x,
    file = path,
    row.names = FALSE,
    na = ""
  )

  if (!file.exists(path) || file.info(path)$size <= 0) {
    stop("Export verification failed: ", filename)
  }

  cat("EXPORTED:", filename, "\n")
}

export_table(
  transferability_summary,
  "height_model_transferability_summary.csv"
)

export_table(
  diameter_quantiles,
  "height_model_diameter_quantiles.csv"
)

export_table(
  coefficient_table,
  "height_model_coefficients.csv"
)

export_table(
  ba_summary,
  "height_model_extrapolated_plot_basal_area.csv"
)

export_table(
  basal_area_overall,
  "height_model_basal_area_overall.csv"
)

export_table(
  plot_sensitivity,
  "height_model_sensitivity_by_plot.csv"
)

export_table(
  combined_results,
  "height_model_sensitivity_combined_11_plots.csv"
)

export_table(
  all_plot_results,
  "height_model_sensitivity_all_96_plots.csv"
)

export_table(
  uncertainty_summary,
  "height_model_sensitivity_uncertainty_summary.csv"
)

export_table(
  baseline_checks,
  "height_model_sensitivity_baseline_validation.csv"
)

export_table(
  unaffected_check,
  "height_model_sensitivity_unaffected_plot_validation.csv"
)

export_table(
  metadata,
  "height_model_sensitivity_run_metadata.csv"
)

# ------------------------------------------------------------
# 9. WRITE REPRODUCIBILITY LOG
# ------------------------------------------------------------

log_output <- c(
  log_output,
  "\n========== EXPORT VALIDATION ==========\n",
  "Baseline validation: PASS\n",
  "Unaffected plot validation: PASS\n",
  "All five scenarios contain 96 plots: PASS\n",
  "Sensitivity table rows: 44\n",
  "Affected plots: 11\n",
  "Extrapolated trees: 17\n",
  "CSV export validation: PASS\n",
  "Production files modified: NONE\n",
  "Original diagnostic scripts modified: NONE\n",
  "Supplementary CSV outputs created: 12\n",
  "\n========== EXPORT COMPLETE ==========\n"
)

writeLines(log_output, con = log_file, useBytes = TRUE)

stopifnot(
  file.exists(log_file),
  all(file.exists(output_paths))
)

cat("\nSupplementary export completed successfully.\n")
cat("CSV directory:", table_dir, "\n")
cat("Log file:", log_file, "\n")
cat("Production files modified: NONE\n")