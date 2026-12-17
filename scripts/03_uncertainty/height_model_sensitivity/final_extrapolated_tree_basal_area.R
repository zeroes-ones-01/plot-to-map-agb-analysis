project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

prepared <- readRDS(
  file.path(project, "data/interim/plot_trees_with_wood_density.rds")
)

biomass_data <- readRDS(
  file.path(project, "data/interim/plot_level_biomass.rds")
)

trees <- prepared$trees
biomass <- biomass_data$plot_biomass

ref_max <- 159.2

cat("\n========== 1. PREPARE TREE BASAL AREA ==========\n")

trees$basal_area_m2 <- pi * (trees$diameter / 200)^2

extrapolated <- trees[
  is.finite(trees$diameter) &
    trees$diameter > ref_max,
]

cat("Total study trees:", nrow(trees), "\n")
cat("Extrapolated trees:", nrow(extrapolated), "\n")

cat("\n========== 2. CALCULATE BASAL AREA BY PLOT ==========\n")

total_ba <- aggregate(
  trees$basal_area_m2,
  by = list(pltID = trees$id),
  FUN = sum
)
names(total_ba)[2] <- "plot_basal_area_m2"

extra_ba <- aggregate(
  extrapolated$basal_area_m2,
  by = list(pltID = extrapolated$id),
  FUN = sum
)
names(extra_ba)[2] <- "extrapolated_basal_area_m2"

extra_count <- aggregate(
  rep(1L, nrow(extrapolated)),
  by = list(pltID = extrapolated$id),
  FUN = sum
)
names(extra_count)[2] <- "extrapolated_tree_count"

ba_summary <- merge(extra_ba, total_ba, by = "pltID")
ba_summary <- merge(ba_summary, extra_count, by = "pltID")

ba_summary$extrapolated_ba_percentage <-
  100 * ba_summary$extrapolated_basal_area_m2 /
  ba_summary$plot_basal_area_m2

biomass_subset <- biomass[
  ,
  c("pltID", "AGB_Mg_plot", "sdAGB_Mg_plot",
    "CI_lower_Mg_plot", "CI_upper_Mg_plot")
]

ba_summary <- merge(
  ba_summary,
  biomass_subset,
  by = "pltID",
  all.x = TRUE
)

ba_summary <- ba_summary[
  order(-ba_summary$extrapolated_ba_percentage),
]

cat("\n========== 3. AFFECTED-PLOT RESULTS ==========\n")

print(ba_summary, row.names = FALSE)

cat("\n========== 4. OVERALL BASAL AREA CONTRIBUTION ==========\n")

total_study_ba <- sum(trees$basal_area_m2)
total_extrapolated_ba <- sum(extrapolated$basal_area_m2)

cat("Total basal area:", total_study_ba, "m2\n")
cat("Extrapolated-tree basal area:", total_extrapolated_ba, "m2\n")

cat(
  "Extrapolated-tree share of total basal area:",
  100 * total_extrapolated_ba / total_study_ba,
  "%\n"
)

cat("\n========== 5. PLOT AGB CONTEXT ==========\n")

cat(
  "Affected plots with matching biomass records:",
  sum(!is.na(ba_summary$AGB_Mg_plot)),
  "of", nrow(ba_summary), "\n"
)

cat(
  "Affected plots with missing biomass records:",
  sum(is.na(ba_summary$AGB_Mg_plot)), "\n"
)

cat("\n========== 6. VALIDATION ==========\n")

cat(
  "All extrapolated trees accounted for:",
  sum(ba_summary$extrapolated_tree_count) == nrow(extrapolated),
  "\n"
)

cat(
  "All affected plot basal areas positive:",
  all(ba_summary$plot_basal_area_m2 > 0),
  "\n"
)

cat(
  "All affected plot IDs match biomass records:",
  all(ba_summary$pltID %in% biomass$pltID),
  "\n"
)

cat(
  "Number of affected plots:",
  length(unique(extrapolated$id)), "\n"
)

cat("\nRead-only diagnostic completed.\n")