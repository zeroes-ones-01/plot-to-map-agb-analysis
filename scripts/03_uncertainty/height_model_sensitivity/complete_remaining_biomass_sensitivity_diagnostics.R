project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

suppressPackageStartupMessages(library(BIOMASS))

cat("\n========== 1. LOAD EXISTING DATA ==========\n")

tree_file <- file.path(project, "data/interim/plot_trees_with_wood_density.rds")
biomass_file <- file.path(project, "data/interim/plot_level_biomass.rds")

stopifnot(file.exists(tree_file), file.exists(biomass_file))

tree_object <- readRDS(tree_file)
biomass_object <- readRDS(biomass_file)

trees <- tree_object$trees
saved <- biomass_object$plot_biomass

required_tree_fields <- c("id", "diameter", "wd", "sd.wd")
required_biomass_fields <- c(
  "pltID", "AGB_Mg_plot", "AGB_Mg_ha",
  "AGB_median_Mg_plot", "sdAGB_Mg_plot",
  "CI_lower_Mg_plot", "CI_upper_Mg_plot"
)

stopifnot(all(required_tree_fields %in% names(trees)))
stopifnot(all(required_biomass_fields %in% names(saved)))
stopifnot(nrow(saved) == 96L)
stopifnot(length(unique(trees$id)) == 96L)

cat("Prepared trees:", nrow(trees), "\n")
cat("Plots:", length(unique(trees$id)), "\n")

cat("\n========== 2. RECONSTRUCT HEIGHT MODEL ==========\n")

data("NouraguesHD", package = "BIOMASS")

HDmodel <- BIOMASS::modelHD(
  D = NouraguesHD$D,
  H = NouraguesHD$H,
  method = "weibull",
  useWeight = TRUE
)

reference_max_dbh <- max(NouraguesHD$D, na.rm = TRUE)
height_RSE <- HDmodel$RSE

cat("Reference maximum DBH:", reference_max_dbh, "cm\n")
cat("Height-model RSE:", height_RSE, "m\n")

stopifnot(is.finite(height_RSE), height_RSE > 0)

cat("\n========== 3. IDENTIFY AFFECTED TREES ==========\n")

extrapolated <- trees$diameter > reference_max_dbh
affected_tree_count <- sum(extrapolated)

affected_plots <- unique(trees$id[extrapolated])

cat("Extrapolated trees:", affected_tree_count, "\n")
cat("Affected plots:", length(affected_plots), "\n")
cat("Share of retained trees:",
    round(100 * affected_tree_count / nrow(trees), 6), "%\n")

stopifnot(affected_tree_count == 17L)
stopifnot(length(affected_plots) == 11L)

cat("\nAffected plot IDs:\n")
print(affected_plots)

cat("\n========== 4. DEFINE PRODUCTION-MATCHING MONTE CARLO ==========\n")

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

  fivePercent <- round(len * 5 / 100)

  chaveError <- function(x, len) {
    largeErrSample <- sample(len, fivePercent)
    D_sd <- 0.0062 * x + 0.0904
    D_sd[largeErrSample] <- 4.64

    myrtruncnorm(
      n = len, mean = x, sd = D_sd,
      lower = 0.1, upper = 500
    )
  }

  D_simu <- suppressWarnings(
    replicate(n, chaveError(D, len))
  )

  WD_simu <- suppressWarnings(
    replicate(
      n,
      myrtruncnorm(
        n = len, mean = WD, sd = errWD,
        lower = 0.08, upper = 1.39
      )
    )
  )

  H_mean <- BIOMASS:::predictHeight(
    D_simu, HDmodel, err = FALSE
  )

  if (length(shift_index) > 0 && height_shift != 0) {
    H_mean[shift_index, ] <-
      H_mean[shift_index, ] + height_shift
  }

  height_error <- matrix(
    rnorm(n = length(D_simu), sd = HDmodel$RSE),
    nrow = nrow(D_simu)
  )

  H_simu <- H_mean + height_error
  H_simu[H_simu <= 0] <- 0.1

  param_4 <- BIOMASS::param_4
  selec <- sample(1:nrow(param_4), n)

  RSE <- param_4[selec, "sd"]
  matRSE <- mapply(
    function(y) rnorm(sd = y, n = len),
    y = RSE
  )

  Ealpha <- param_4[selec, "intercept"]
  Ebeta <- param_4[selec, "logagbt"]

  Comp <- t(log(WD_simu * H_simu * D_simu^2)) * Ebeta + Ealpha
  Comp <- t(Comp) + matRSE

  AGB_simu <- exp(Comp) / 1000
  sum_AGB_simu <- colSums(AGB_simu, na.rm = TRUE)

  ci <- quantile(
    sum_AGB_simu,
    probs = c(0.025, 0.975),
    names = FALSE
  )

  list(
    meanAGB = mean(sum_AGB_simu),
    medAGB = median(sum_AGB_simu),
    sdAGB = sd(sum_AGB_simu),
    CI_lower = ci[1],
    CI_upper = ci[2],
    CI_width = ci[2] - ci[1]
  )
}

cat("\n========== 5. RUN BASELINE AND SENSITIVITY SCENARIOS ==========\n")

plot_ids <- unique(trees$id)

scenarios <- c(
  baseline = 0,
  minus_2_RSE = -2 * height_RSE,
  minus_1_RSE = -1 * height_RSE,
  plus_1_RSE = 1 * height_RSE,
  plus_2_RSE = 2 * height_RSE
)

run_scenario <- function(height_shift) {

  set.seed(20261214)

  output <- vector("list", length(plot_ids))
  names(output) <- as.character(plot_ids)

  for (plot_id in plot_ids) {

    plot_trees <- trees[trees$id == plot_id, , drop = FALSE]

    D <- plot_trees$diameter
    WD <- plot_trees$wd
    errWD <- plot_trees$sd.wd

    shift_index <- which(D > reference_max_dbh)

    result <- custom_agb(
      D = D,
      WD = WD,
      errWD = errWD,
      HDmodel = HDmodel,
      shift_index = shift_index,
      height_shift = height_shift,
      n = 1000
    )

    output[[as.character(plot_id)]] <- data.frame(
      pltID = as.character(plot_id),
      meanAGB = result$meanAGB,
      medAGB = result$medAGB,
      sdAGB = result$sdAGB,
      CI_lower = result$CI_lower,
      CI_upper = result$CI_upper,
      CI_width = result$CI_width,
      extrapolated_tree_count = length(shift_index)
    )
  }

  do.call(rbind, output)
}

scenario_results <- list()

for (scenario_name in names(scenarios)) {

  cat("Running:", scenario_name,
      "| expected-height shift:", scenarios[[scenario_name]], "m\n")

  scenario_results[[scenario_name]] <-
    run_scenario(scenarios[[scenario_name]])
}

cat("\n========== 6. VALIDATE BASELINE AGAINST SAVED RESULTS ==========\n")

baseline <- scenario_results$baseline

saved_order <- match(baseline$pltID, as.character(saved$pltID))

stopifnot(!anyNA(saved_order))

saved_matched <- saved[saved_order, ]

baseline_checks <- data.frame(
  statistic = c(
    "Mean AGB",
    "Median AGB",
    "Monte Carlo SD",
    "95% CI lower limit",
    "95% CI upper limit"
  ),
  max_absolute_difference = c(
    max(abs(baseline$meanAGB - saved_matched$AGB_Mg_plot)),
    max(abs(baseline$medAGB - saved_matched$AGB_median_Mg_plot)),
    max(abs(baseline$sdAGB - saved_matched$sdAGB_Mg_plot)),
    max(abs(baseline$CI_lower - saved_matched$CI_lower_Mg_plot)),
    max(abs(baseline$CI_upper - saved_matched$CI_upper_Mg_plot))
  )
)

print(baseline_checks, row.names = FALSE)

baseline_valid <- all(
  baseline_checks$max_absolute_difference < 1e-8
)

cat("\nAll baseline summary statistics reproduced within 1e-8:",
    baseline_valid, "\n")

if (!baseline_valid) {
  stop("Baseline validation failed. Do not interpret scenario results.")
}

cat("\n========== 7. AFFECTED-PLOT SUMMARY CHANGES ==========\n")

affected_ids <- as.character(affected_plots)

baseline_affected <- baseline[
  baseline$pltID %in% affected_ids, ]

plot_sensitivity <- do.call(
  rbind,
  lapply(names(scenarios)[-1], function(scenario_name) {

    current <- scenario_results[[scenario_name]]
    current <- current[current$pltID %in% affected_ids, ]

    base <- baseline_affected[
      match(current$pltID, baseline_affected$pltID), ]

    data.frame(
      scenario = scenario_name,
      pltID = current$pltID,

      baseline_mean = base$meanAGB,
      scenario_mean = current$meanAGB,
      mean_change = current$meanAGB - base$meanAGB,
      mean_change_pct =
        100 * (current$meanAGB - base$meanAGB) / base$meanAGB,

      baseline_median = base$medAGB,
      scenario_median = current$medAGB,
      median_change = current$medAGB - base$medAGB,

      baseline_SD = base$sdAGB,
      scenario_SD = current$sdAGB,
      SD_change = current$sdAGB - base$sdAGB,
      SD_change_pct =
        100 * (current$sdAGB - base$sdAGB) / base$sdAGB,

      baseline_CI_lower = base$CI_lower,
      scenario_CI_lower = current$CI_lower,
      lower_limit_change = current$CI_lower - base$CI_lower,

      baseline_CI_upper = base$CI_upper,
      scenario_CI_upper = current$CI_upper,
      upper_limit_change = current$CI_upper - base$CI_upper,

      baseline_CI_width = base$CI_width,
      scenario_CI_width = current$CI_width,
      CI_width_change = current$CI_width - base$CI_width,
      CI_width_change_pct =
        100 * (current$CI_width - base$CI_width) / base$CI_width,

      abs_mean_change_over_baseline_SD =
        abs(current$meanAGB - base$meanAGB) / base$sdAGB,

      abs_mean_change_over_baseline_CI_halfwidth =
        abs(current$meanAGB - base$meanAGB) /
        (base$CI_width / 2),

      baseline_CI_overlap =
        pmax(
          0,
          pmin(base$CI_upper, current$CI_upper) -
          pmax(base$CI_lower, current$CI_lower)
        ),

      baseline_CI_overlap_pct =
        100 * pmax(
          0,
          pmin(base$CI_upper, current$CI_upper) -
          pmax(base$CI_lower, current$CI_lower)
        ) / base$CI_width
    )
  })
)

plot_sensitivity <- plot_sensitivity[
  order(plot_sensitivity$scenario, plot_sensitivity$pltID), ]

cat("\nPlot-level sensitivity results:\n")
print(plot_sensitivity, row.names = FALSE, digits = 6)

cat("\n========== 8. COMBINED BIOMASS OF 11 AFFECTED PLOTS ==========\n")

combined_results <- do.call(
  rbind,
  lapply(names(scenarios), function(scenario_name) {

    current <- scenario_results[[scenario_name]]
    current <- current[current$pltID %in% affected_ids, ]

    data.frame(
      scenario = scenario_name,
      summed_plot_biomass_Mg = sum(current$meanAGB),
      sum_of_plot_medians_Mg = sum(current$medAGB),
      sum_of_plot_SD_Mg = sum(current$sdAGB),
      approximate_independent_MC_SD_Mg =
        sqrt(sum(current$sdAGB^2)),
      sum_of_plot_CI_widths_Mg = sum(current$CI_width)
    )
  })
)

baseline_combined <- combined_results[
  combined_results$scenario == "baseline",
  "summed_plot_biomass_Mg"
]

combined_results$change_Mg <-
  combined_results$summed_plot_biomass_Mg - baseline_combined

combined_results$change_pct <-
  100 * combined_results$change_Mg / baseline_combined

combined_results$change_over_baseline_approx_SD <-
  abs(combined_results$change_Mg) /
  combined_results$approximate_independent_MC_SD_Mg[1]

print(combined_results, row.names = FALSE, digits = 6)

cat("\nNote: The approximate combined Monte Carlo SD assumes",
    "independent plot-level simulation uncertainty.\n")
cat("The sum is for these 11 sampled plots only, not a regional total.\n")

cat("\n========== 9. DESCRIPTIVE MEAN ACROSS ALL 96 PLOTS ==========\n")

all_plot_results <- do.call(
  rbind,
  lapply(names(scenarios), function(scenario_name) {

    current <- scenario_results[[scenario_name]]

    data.frame(
      scenario = scenario_name,
      mean_AGB_96_plots = mean(current$meanAGB),
      sum_AGB_96_plots = sum(current$meanAGB),
      affected_plot_mean = mean(
        current$meanAGB[current$pltID %in% affected_ids]
      )
    )
  })
)

baseline_96_mean <- all_plot_results$mean_AGB_96_plots[
  all_plot_results$scenario == "baseline"
]

all_plot_results$change_in_96_plot_mean <-
  all_plot_results$mean_AGB_96_plots - baseline_96_mean

all_plot_results$change_in_96_plot_mean_pct <-
  100 * all_plot_results$change_in_96_plot_mean / baseline_96_mean

print(all_plot_results, row.names = FALSE, digits = 6)

cat("\n========== 10. COMPARISON WITH ORIGINAL MONTE CARLO UNCERTAINTY ==========\n")

uncertainty_summary <- do.call(
  rbind,
  lapply(names(scenarios)[-1], function(scenario_name) {

    x <- plot_sensitivity[
      plot_sensitivity$scenario == scenario_name, ]

    data.frame(
      scenario = scenario_name,
      affected_plot_count = nrow(x),

      mean_abs_change_Mg_ha = mean(abs(x$mean_change)),
      maximum_abs_change_Mg_ha = max(abs(x$mean_change)),

      mean_abs_change_as_fraction_of_baseline_SD =
        mean(x$abs_mean_change_over_baseline_SD),

      maximum_abs_change_as_fraction_of_baseline_SD =
        max(x$abs_mean_change_over_baseline_SD),

      plots_change_exceeds_baseline_SD =
        sum(x$abs_mean_change_over_baseline_SD > 1),

      plots_change_exceeds_half_CI_width =
        sum(x$abs_mean_change_over_baseline_CI_halfwidth > 1),

      mean_SD_change_pct = mean(x$SD_change_pct),
      mean_CI_width_change_pct = mean(x$CI_width_change_pct),

      plots_with_nonoverlapping_baseline_CI =
        sum(x$baseline_CI_overlap_pct == 0)
    )
  })
)

print(uncertainty_summary, row.names = FALSE, digits = 6)

cat("\n========== 11. CHECK UNAFFECTED PLOTS ==========\n")

unaffected_ids <- setdiff(as.character(plot_ids), affected_ids)

unaffected_check <- do.call(
  rbind,
  lapply(names(scenarios)[-1], function(scenario_name) {

    current <- scenario_results[[scenario_name]]

    current_unaffected <- current[
      current$pltID %in% unaffected_ids, ]

    base_unaffected <- baseline[
      baseline$pltID %in% unaffected_ids, ]

    data.frame(
      scenario = scenario_name,
      unaffected_plot_count = nrow(current_unaffected),
      maximum_absolute_mean_difference =
        max(abs(
          current_unaffected$meanAGB -
          base_unaffected$meanAGB
        )),
      maximum_absolute_SD_difference =
        max(abs(
          current_unaffected$sdAGB -
          base_unaffected$sdAGB
        )),
      maximum_absolute_CI_width_difference =
        max(abs(
          current_unaffected$CI_width -
          base_unaffected$CI_width
        ))
    )
  })
)

print(unaffected_check, row.names = FALSE, digits = 10)

cat("\n========== 12. FINAL VALIDATION ==========\n")

stopifnot(all(unaffected_check$maximum_absolute_mean_difference < 1e-8))
stopifnot(all(unaffected_check$maximum_absolute_SD_difference < 1e-8))
stopifnot(all(unaffected_check$maximum_absolute_CI_width_difference < 1e-8))

stopifnot(all(vapply(
  scenario_results,
  function(x) nrow(x) == 96L,
  logical(1)
)))

cat("Baseline validation: PASS\n")
cat("All five scenarios contain 96 plots: PASS\n")
cat("Unaffected plots unchanged across scenarios: PASS\n")
cat("Project files modified: NONE\n")
cat("Temporary script only; no project outputs written.\n")

cat("\n========== DIAGNOSTIC COMPLETE ==========\n")