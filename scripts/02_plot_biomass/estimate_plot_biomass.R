# ============================================================
# Sequential plot-level above-ground biomass estimation
# ============================================================

library(BIOMASS)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

input_file <- file.path(
  project,
  "data/interim/plot_trees_with_wood_density.rds"
)

output_dir <- file.path(
  project,
  "data/interim"
)

output_rds <- file.path(
  output_dir,
  "plot_level_biomass.rds"
)

output_csv <- file.path(
  output_dir,
  "plot_level_biomass.csv"
)

# ------------------------------------------------------------
# 1. Validate inputs and outputs
# ------------------------------------------------------------

if (!file.exists(input_file)) {
  stop("Prepared tree dataset not found.")
}

if (file.exists(output_rds) || file.exists(output_csv)) {
  stop("An output file already exists. No files were overwritten.")
}

prepared <- readRDS(input_file)

trees <- prepared$trees

required_columns <- c(
  "id", "diameter", "wd", "sd.wd", "size", "year"
)

if (!all(required_columns %in% names(trees))) {
  stop("Prepared dataset is missing required columns.")
}

if (nrow(trees) != 27712) {
  stop("Unexpected number of prepared tree records.")
}

if (length(unique(trees$id)) != 96) {
  stop("Unexpected number of plots.")
}

if (anyNA(trees$diameter) ||
    anyNA(trees$wd) ||
    anyNA(trees$sd.wd) ||
    anyNA(trees$size)) {
  stop("Missing values detected in essential model inputs.")
}

# ------------------------------------------------------------
# 2. Fit height-diameter model
# ------------------------------------------------------------

cat("\n========== 1. HEIGHT-DIAMETER MODEL ==========\n")

data("NouraguesHD", package = "BIOMASS")

HDmodel <- modelHD(
  D = NouraguesHD$D,
  H = NouraguesHD$H,
  method = "weibull",
  useWeight = TRUE
)

cat("Model method:", HDmodel$method, "\n")
cat("Model RSE:", HDmodel$RSE, "m\n")

# Reproduce the tutorial's predicted-height step.
# AGBmonteCarlo uses HDmodel directly for height simulation.

height_prediction <- retrieveH(
  D = trees$diameter,
  model = HDmodel
)

trees$height_predicted <- height_prediction$H

if (length(trees$height_predicted) != nrow(trees) ||
    anyNA(trees$height_predicted) ||
    any(!is.finite(trees$height_predicted))) {
  stop("Height prediction validation failed.")
}

cat("Predicted tree heights:", length(trees$height_predicted), "\n")
cat("Missing predicted heights:",
    sum(is.na(trees$height_predicted)), "\n")

# ------------------------------------------------------------
# 3. Define plot groups
# ------------------------------------------------------------

plot_ids <- unique(trees$id)

if (length(plot_ids) != 96) {
  stop("Plot grouping validation failed.")
}

plot_results <- vector("list", length(plot_ids))

names(plot_results) <- plot_ids

# Reproducible random-number sequence
set.seed(20261214)

# ------------------------------------------------------------
# 4. Run Monte Carlo simulations sequentially
# ------------------------------------------------------------

cat("\n========== 2. MONTE CARLO PROCESSING ==========\n")

for (i in seq_along(plot_ids)) {

  current_id <- plot_ids[i]

  plot_tree <- trees[
    trees$id == current_id,
    ,
    drop = FALSE
  ]

  cat(
    "\nProcessing plot ",
    i, "/", length(plot_ids),
    ": ", current_id,
    " (", nrow(plot_tree), " trees)\n",
    sep = ""
  )

  if (length(unique(plot_tree$size)) != 1) {
    stop("Inconsistent plot area detected: ", current_id)
  }

  area_ha <- unique(plot_tree$size) / 10000

  if (!is.finite(area_ha) || area_ha <= 0) {
    stop("Invalid plot area detected: ", current_id)
  }

  result <- tryCatch(
    AGBmonteCarlo(
      D = plot_tree$diameter,
      WD = plot_tree$wd,
      errWD = plot_tree$sd.wd,
      HDmodel = HDmodel,
      Dpropag = "chave2004",
      n = 1000
    ),
    error = function(e) {
      stop(
        "Monte Carlo estimation failed for plot ",
        current_id,
        ": ",
        conditionMessage(e)
      )
    }
  )

  expected_components <- c(
    "meanAGB",
    "medAGB",
    "sdAGB",
    "credibilityAGB",
    "AGB_simu"
  )

  if (!all(expected_components %in% names(result))) {
    stop("Unexpected Monte Carlo output for plot: ", current_id)
  }

  if (anyNA(result$AGB_simu) ||
      any(!is.finite(result$AGB_simu))) {
    stop("Invalid simulation values for plot: ", current_id)
  }

  if (length(result$meanAGB) != 1 ||
      length(result$medAGB) != 1 ||
      length(result$sdAGB) != 1) {
    stop("Unexpected summary statistics for plot: ", current_id)
  }

  ci <- as.numeric(unlist(
    result$credibilityAGB,
    use.names = FALSE
  ))

  if (length(ci) != 2 || any(!is.finite(ci))) {
    stop("Invalid credibility interval for plot: ", current_id)
  }

  plot_results[[current_id]] <- data.frame(
    pltID = current_id,
    tree_count = nrow(plot_tree),
    SIZE_HA = area_ha,
    AVG_YEAR = unique(plot_tree$year),
    AGB_Mg_plot = as.numeric(result$meanAGB),
    AGB_median_Mg_plot = as.numeric(result$medAGB),
    sdAGB_Mg_plot = as.numeric(result$sdAGB),
    CI_lower_Mg_plot = ci[1],
    CI_upper_Mg_plot = ci[2],
    AGB_Mg_ha = as.numeric(result$meanAGB) / area_ha,
    sdAGB_Mg_ha = as.numeric(result$sdAGB) / area_ha,
    CI_lower_Mg_ha = ci[1] / area_ha,
    CI_upper_Mg_ha = ci[2] / area_ha,
    stringsAsFactors = FALSE
  )

  # Release the current plot's simulation matrix.
  rm(result, plot_tree)
  invisible(gc())

  cat("Completed:", current_id, "\n")
}

# ------------------------------------------------------------
# 5. Assemble and validate plot-level results
# ------------------------------------------------------------

cat("\n========== 3. RESULT VALIDATION ==========\n")

plot_biomass <- do.call(
  rbind,
  plot_results
)

rownames(plot_biomass) <- NULL

if (nrow(plot_biomass) != length(plot_ids)) {
  stop("Incorrect number of plot-level results.")
}

if (anyDuplicated(plot_biomass$pltID)) {
  stop("Duplicate plot identifiers in final results.")
}

if (!setequal(plot_biomass$pltID, plot_ids)) {
  stop("Some plots are missing from the final results.")
}

numeric_columns <- vapply(
  plot_biomass,
  is.numeric,
  logical(1)
)

if (any(!is.finite(as.matrix(
  plot_biomass[, numeric_columns, drop = FALSE]
)))) {
  stop("Non-finite numerical values detected.")
}

if (any(plot_biomass$AGB_Mg_plot < 0) ||
    any(plot_biomass$AGB_Mg_ha < 0)) {
  stop("Negative biomass estimates detected.")
}

cat("Expected plots:", length(plot_ids), "\n")
cat("Processed plots:", nrow(plot_biomass), "\n")
cat("Unique plot IDs:", length(unique(plot_biomass$pltID)), "\n")
cat("Missing biomass estimates:",
    sum(is.na(plot_biomass$AGB_Mg_ha)), "\n")

# ------------------------------------------------------------
# 6. Save results and provenance
# ------------------------------------------------------------

run_metadata <- list(
  processing_date = Sys.time(),
  source_file = input_file,
  tree_records = nrow(trees),
  plot_count = length(plot_ids),
  diameter_threshold_cm = 10,
  monte_carlo_iterations = 1000,
  random_seed = 20261214,
  height_diameter_method = HDmodel$method,
  height_diameter_RSE_m = HDmodel$RSE,
  diameter_uncertainty_method = "chave2004",
  biomass_package_version = as.character(
    packageVersion("BIOMASS")
  ),
  r_version = R.version.string,
  output_units = list(
    plot_biomass = "Mg/plot",
    area_normalised_biomass = "Mg/ha"
  )
)

final_output <- list(
  plot_biomass = plot_biomass,
  metadata = run_metadata
)

temporary_rds <- paste0(output_rds, ".tmp")

saveRDS(
  final_output,
  file = temporary_rds,
  version = 3
)

if (!file.rename(temporary_rds, output_rds)) {
  unlink(temporary_rds)
  stop("Could not save final RDS output.")
}

write.csv(
  plot_biomass,
  file = output_csv,
  row.names = FALSE
)

cat("\n========== 4. OUTPUT SAVED ==========\n")
cat("RDS:", output_rds, "\n")
cat("CSV:", output_csv, "\n")
cat("Plots processed successfully:", nrow(plot_biomass), "\n")

cat("\n========== 5. BIOMASS SUMMARY ==========\n")
print(summary(plot_biomass$AGB_Mg_ha))

cat("\nAll plot-level calculations completed.\n")