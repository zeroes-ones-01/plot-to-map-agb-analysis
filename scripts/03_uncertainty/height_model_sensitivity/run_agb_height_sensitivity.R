suppressPackageStartupMessages(library(BIOMASS))

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"
seed <- 20261214
n_sim <- 1000

cat("\n========== 1. LOAD AND VALIDATE INPUTS ==========\n")

prepared <- readRDS(file.path(
  project, "data/interim/plot_trees_with_wood_density.rds"
))

saved <- readRDS(file.path(
  project, "data/interim/plot_level_biomass.rds"
))

trees <- prepared$trees
saved_biomass <- saved$plot_biomass

data("NouraguesHD", package = "BIOMASS")

HDmodel <- modelHD(
  D = NouraguesHD$D,
  H = NouraguesHD$H,
  method = "weibull",
  useWeight = TRUE
)

reference_max <- max(NouraguesHD$D, na.rm = TRUE)
rse <- HDmodel$RSE

if (nrow(trees) != 27712 ||
    length(unique(trees$id)) != 96 ||
    !identical(unique(trees$id), saved_biomass$pltID)) {
  stop("Input or plot-order validation failed.")
}

if (!is.finite(rse) || rse <= 0) {
  stop("Invalid height-model RSE.")
}

trees$extrapolated <- trees$diameter > reference_max

cat("Prepared trees:", nrow(trees), "\n")
cat("Plots:", length(unique(trees$id)), "\n")
cat("Reference maximum DBH:", reference_max, "cm\n")
cat("Height-model RSE:", rse, "m\n")
cat("Extrapolated trees:", sum(trees$extrapolated), "\n")

if (sum(trees$extrapolated) != 17) {
  stop("Expected 17 extrapolated trees; observed a different count.")
}

plot_ids <- unique(trees$id)

# ------------------------------------------------------------
# 2. Faithful reproduction of the relevant package calculation
# ------------------------------------------------------------

custom_agb <- function(D, WD, errWD, HDmodel, shift_index,
                       height_shift = 0, n = 1000) {

  len <- length(D)

  myrtruncnorm <- function(n, lower = -1, upper = 1,
                           mean = 0, sd = 1) {
    qnorm(
      p = runif(
        n = n,
        min = pnorm(lower, mean = mean, sd = sd),
        max = pnorm(upper, mean = mean, sd = sd)
      ),
      mean = mean,
      sd = sd
    )
  }

  fivePercent <- round(len * 5/100)

  chaveError <- function(x, len) {
    largeErrSample <- sample(len, fivePercent)
    D_sd <- 0.0062 * x + 0.0904
    D_sd[largeErrSample] <- 4.64

    x <- myrtruncnorm(
      n = len,
      mean = x,
      sd = D_sd,
      lower = 0.1,
      upper = 500
    )

    return(x)
  }

  D_simu <- suppressWarnings(
    replicate(n, chaveError(D, len))
  )

  WD_simu <- suppressWarnings(
    replicate(
      n,
      myrtruncnorm(
        n = len,
        mean = WD,
        sd = errWD,
        lower = 0.08,
        upper = 1.39
      )
    )
  )

  # Obtain the deterministic Weibull predictions for the
  # simulated diameters. This step consumes no random numbers.
  H_mean <- BIOMASS:::predictHeight(
    D_simu,
    HDmodel,
    err = FALSE
  )

  # Apply the scenario adjustment only to the 17 originally
  # extrapolated trees, before adding the production residual error.
  if (length(shift_index) > 0 && height_shift != 0) {
    H_mean[shift_index, ] <-
      H_mean[shift_index, ] + height_shift
  }

  # Reproduce the production predictHeight(err = TRUE)
  # residual-error draw.
  height_error <- matrix(
    rnorm(
      n = length(D_simu),
      sd = HDmodel$RSE
    ),
    nrow = nrow(D_simu)
  )

  H_simu <- H_mean + height_error
  H_simu[H_simu <= 0] <- 0.1

  # Reproduce the BIOMASS allometric parameter sampling.
  param_4 <- BIOMASS::param_4
  selec <- sample(1:nrow(param_4), n)

  RSE <- param_4[selec, "sd"]

  matRSE <- mapply(
    function(y) rnorm(sd = y, n = len),
    y = RSE
  )

  Ealpha <- param_4[selec, "intercept"]
  Ebeta <- param_4[selec, "logagbt"]

  Comp <- t(log(WD_simu * H_simu * D_simu^2)) *
    Ebeta + Ealpha

  Comp <- t(Comp) + matRSE

  AGB_simu <- exp(Comp) / 1000

  sum_AGB_simu <- colSums(AGB_simu, na.rm = TRUE)

  list(
    meanAGB = mean(sum_AGB_simu),
    medAGB = median(sum_AGB_simu),
    sdAGB = sd(sum_AGB_simu),
    credibilityAGB = quantile(
      sum_AGB_simu,
      probs = c(0.025, 0.975)
    )
  )
}

# ------------------------------------------------------------
# 3. Run a complete scenario in production plot order
# ------------------------------------------------------------

run_package_baseline <- function() {

  set.seed(seed)

  output <- vector("list", length(plot_ids))
  names(output) <- plot_ids

  for (i in seq_along(plot_ids)) {

    id <- plot_ids[i]
    x <- trees[trees$id == id, , drop = FALSE]

    result <- BIOMASS::AGBmonteCarlo(
      D = x$diameter,
      WD = x$wd,
      errWD = x$sd.wd,
      HDmodel = HDmodel,
      Dpropag = "chave2004",
      n = n_sim
    )

    output[[id]] <- c(
      mean = result$meanAGB,
      median = result$medAGB,
      sd = result$sdAGB,
      lower = result$credibilityAGB[1],
      upper = result$credibilityAGB[2]
    )
  }

  output
}

run_custom_scenario <- function(height_shift = 0) {

  set.seed(seed)

  output <- vector("list", length(plot_ids))
  names(output) <- plot_ids

  for (i in seq_along(plot_ids)) {

    id <- plot_ids[i]
    x <- trees[trees$id == id, , drop = FALSE]

    shift_index <- which(x$extrapolated)

    result <- custom_agb(
      D = x$diameter,
      WD = x$wd,
      errWD = x$sd.wd,
      HDmodel = HDmodel,
      shift_index = shift_index,
      height_shift = height_shift,
      n = n_sim
    )

    output[[id]] <- c(
      mean = result$meanAGB,
      median = result$medAGB,
      sd = result$sdAGB,
      lower = result$credibilityAGB[1],
      upper = result$credibilityAGB[2]
    )
  }

  output
}

# ------------------------------------------------------------
# 4. Verify exact baseline reproduction
# ------------------------------------------------------------

cat("\n========== 2. BASELINE REPRODUCTION CHECK ==========\n")

package_baseline <- run_package_baseline()
custom_baseline <- run_custom_scenario(0)

package_matrix <- do.call(rbind, package_baseline)
custom_matrix <- do.call(rbind, custom_baseline)

baseline_difference <- abs(package_matrix - custom_matrix)

max_difference <- max(baseline_difference, na.rm = TRUE)

cat("Maximum absolute difference:", max_difference, "\n")
cat(
  "Baseline reproduction identical:",
  isTRUE(all.equal(
    package_matrix,
    custom_matrix,
    tolerance = 1e-10,
    check.attributes = FALSE
  )),
  "\n"
)

if (!isTRUE(all.equal(
  package_matrix,
  custom_matrix,
  tolerance = 1e-10,
  check.attributes = FALSE
))) {
  stop(
    "Custom baseline does not reproduce BIOMASS output. ",
    "Sensitivity scenarios have not been run."
  )
}

# ------------------------------------------------------------
# 5. Compare reproduced baseline with saved production results
# ------------------------------------------------------------

cat("\n========== 3. SAVED RESULT RECONCILIATION ==========\n")

saved_mean <- saved_biomass$AGB_Mg_plot[
  match(plot_ids, saved_biomass$pltID)
]

reproduced_mean <- package_matrix[, "mean"]

saved_difference <- reproduced_mean - saved_mean

cat("Maximum absolute difference from saved means:",
    max(abs(saved_difference)), "\n")

cat("Mean absolute difference from saved means:",
    mean(abs(saved_difference)), "\n")

cat(
  "Saved means reproduced within 1e-8:",
  all(abs(saved_difference) < 1e-8),
  "\n"
)

# ------------------------------------------------------------
# 6. Run height sensitivity scenarios
# ------------------------------------------------------------

cat("\n========== 4. HEIGHT SENSITIVITY SCENARIOS ==========\n")

scenario_shifts <- c(
  lower_2_RSE = -2 * rse,
  lower_1_RSE = -rse,
  baseline = 0,
  upper_1_RSE = rse,
  upper_2_RSE = 2 * rse
)

scenario_results <- list(
  baseline = custom_baseline
)

for (scenario in names(scenario_shifts)) {

  if (scenario == "baseline") next

  shift <- scenario_shifts[[scenario]]

  cat(
    "\nRunning", scenario,
    "with expected-height adjustment", shift, "m\n"
  )

  scenario_results[[scenario]] <-
    run_custom_scenario(shift)
}

# ------------------------------------------------------------
# 7. Build affected-plot comparison
# ------------------------------------------------------------

affected_ids <- unique(trees$id[trees$extrapolated])

comparison <- do.call(
  rbind,
  lapply(affected_ids, function(id) {

    baseline <- scenario_results$baseline[[id]]["mean"]

    data.frame(
      pltID = id,
      baseline_Mg_ha = as.numeric(baseline),
      lower_2_RSE_Mg_ha =
        as.numeric(scenario_results$lower_2_RSE[[id]]["mean"]),
      lower_1_RSE_Mg_ha =
        as.numeric(scenario_results$lower_1_RSE[[id]]["mean"]),
      upper_1_RSE_Mg_ha =
        as.numeric(scenario_results$upper_1_RSE[[id]]["mean"]),
      upper_2_RSE_Mg_ha =
        as.numeric(scenario_results$upper_2_RSE[[id]]["mean"]),
      stringsAsFactors = FALSE
    )
  })
)

comparison$lower_2_RSE_change_pct <-
  100 * (comparison$lower_2_RSE_Mg_ha -
         comparison$baseline_Mg_ha) /
  comparison$baseline_Mg_ha

comparison$lower_1_RSE_change_pct <-
  100 * (comparison$lower_1_RSE_Mg_ha -
         comparison$baseline_Mg_ha) /
  comparison$baseline_Mg_ha

comparison$upper_1_RSE_change_pct <-
  100 * (comparison$upper_1_RSE_Mg_ha -
         comparison$baseline_Mg_ha) /
  comparison$baseline_Mg_ha

comparison$upper_2_RSE_change_pct <-
  100 * (comparison$upper_2_RSE_Mg_ha -
         comparison$baseline_Mg_ha) /
  comparison$baseline_Mg_ha

cat("\n========== 5. AFFECTED-PLOT RESULTS ==========\n")
print(comparison, row.names = FALSE, digits = 6)

# ------------------------------------------------------------
# 8. Summarise sensitivity across affected plots
# ------------------------------------------------------------

cat("\n========== 6. SENSITIVITY SUMMARY ==========\n")

for (scenario in c(
  "lower_2_RSE",
  "lower_1_RSE",
  "upper_1_RSE",
  "upper_2_RSE"
)) {

  values <- vapply(
    affected_ids,
    function(id) scenario_results[[scenario]][[id]]["mean"],
    numeric(1)
  )

  baseline_values <- vapply(
    affected_ids,
    function(id) scenario_results$baseline[[id]]["mean"],
    numeric(1)
  )

  differences <- values - baseline_values
  percentages <- 100 * differences / baseline_values

  cat("\nScenario:", scenario, "\n")
  cat("Mean absolute change (Mg/ha):",
      mean(abs(differences)), "\n")
  cat("Maximum absolute change (Mg/ha):",
      max(abs(differences)), "\n")
  cat("Mean percentage change:",
      mean(percentages), "%\n")
  cat("Minimum percentage change:",
      min(percentages), "%\n")
  cat("Maximum percentage change:",
      max(percentages), "%\n")
}

cat("\n========== 7. VALIDATION ==========\n")
cat("Affected plots:", length(affected_ids), "\n")
cat("Affected trees:", sum(trees$extrapolated), "\n")
cat("Iterations per plot:", n_sim, "\n")
cat("Random seed:", seed, "\n")
cat("Height-model RSE:", rse, "m\n")
cat("No project files were written or modified.\n")
cat("\nSensitivity diagnostic completed.\n")