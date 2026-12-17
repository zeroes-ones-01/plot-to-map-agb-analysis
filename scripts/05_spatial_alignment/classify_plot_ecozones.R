project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

spatial_path <- file.path(
  project, "data/interim/plot_biomass_spatial_input.rds"
)

tree_path <- file.path(
  project, "data/interim/plot_trees_with_wood_density.rds"
)

working_data <- file.path(
  project, "data/working_inputs"
)

function_path <- file.path(
  project, "scripts/00_setup/BiomePair_sf.R"
)

output_rds <- file.path(
  project, "data/interim/plot_biomass_ecological_classification.rds"
)

output_csv <- file.path(
  project, "data/interim/plot_biomass_ecological_classification.csv"
)

comparison_csv <- file.path(
  project, "data/interim/plot_ecological_classification_comparison.csv"
)

# ------------------------------------------------------------
# 1. Protect existing outputs
# ------------------------------------------------------------

if (any(file.exists(c(output_rds, output_csv, comparison_csv)))) {
  stop("An output file already exists. Inspect it before proceeding.")
}

# ------------------------------------------------------------
# 2. Load inputs and classification function
# ------------------------------------------------------------

spatial_object <- readRDS(spatial_path)
spatial <- spatial_object$spatial_input

tree_object <- readRDS(tree_path)
trees <- tree_object$trees

if (!file.exists(function_path)) {
  stop("BiomePair_sf.R was not found.")
}

source(function_path)

if (!exists("BiomePair_sf") || !is.function(BiomePair_sf)) {
  stop("BiomePair_sf() did not load successfully.")
}

# ------------------------------------------------------------
# 3. Prepare existing inventory classifications
# ------------------------------------------------------------

required_tree <- c("id", "fez", "gez")

if (!all(required_tree %in% names(trees))) {
  stop("Required reference classification fields are missing.")
}

reference <- unique(trees[, required_tree])

if (anyDuplicated(reference$id)) {
  stop("Some inventory plots have conflicting FEZ/GEZ values.")
}

if (nrow(reference) != length(unique(trees$id))) {
  stop("Reference classification count does not reconcile.")
}

if (!setequal(spatial$pltID, reference$id)) {
  stop("Spatial and tree inventory plot IDs do not match.")
}

# ------------------------------------------------------------
# 4. Classify plots using ecological-zone polygons
# ------------------------------------------------------------

classified <- BiomePair_sf(
  df = spatial,
  data_dir = working_data
)

required_output <- c(
  "pltID", "POINT_X", "POINT_Y",
  "ZONE", "FAO.ecozone", "GEZ"
)

if (!all(required_output %in% names(classified))) {
  stop("Expected classification fields were not returned.")
}

if (anyNA(classified$pltID) ||
    anyNA(classified$ZONE) ||
    anyNA(classified$FAO.ecozone) ||
    anyNA(classified$GEZ)) {
  stop("Missing plot IDs or ecological classifications detected.")
}

# ------------------------------------------------------------
# 5. Compare polygon classifications with inventory labels
# ------------------------------------------------------------

reference_index <- match(classified$pltID, reference$id)

comparison <- classified[, c(
  "pltID", "ZONE", "FAO.ecozone", "GEZ"
)]

comparison$reference_fez <- reference$fez[reference_index]
comparison$reference_gez <- reference$gez[reference_index]

comparison$fez_match <- (
  tolower(trimws(as.character(comparison$FAO.ecozone))) ==
    tolower(trimws(as.character(comparison$reference_fez)))
)

comparison$gez_match <- (
  tolower(trimws(as.character(comparison$GEZ))) ==
    tolower(trimws(as.character(comparison$reference_gez)))
)

comparison$both_match <- (
  comparison$fez_match & comparison$gez_match
)

# ------------------------------------------------------------
# 6. Identify multiple polygon assignments
# ------------------------------------------------------------

assignment_counts <- as.data.frame(
  table(classified$pltID),
  stringsAsFactors = FALSE
)

names(assignment_counts) <- c("pltID", "assignment_count")

assignment_counts$assignment_count <- as.integer(
  assignment_counts$assignment_count
)

multiple_assignments <- assignment_counts[
  assignment_counts$assignment_count > 1,
]

# ------------------------------------------------------------
# 7. Preserve outputs and metadata
# ------------------------------------------------------------

metadata <- list(
  processing_date = Sys.time(),
  classification_function = function_path,
  ecological_zone_source = file.path(working_data, "eco_zone.shp"),
  geographical_region_source = file.path(working_data, "world_region.shp"),
  input_plot_count = nrow(spatial),
  classified_plot_count = length(unique(classified$pltID)),
  classification_record_count = nrow(classified),
  multiple_assignment_plot_count = nrow(multiple_assignments),
  classification_method = "Two-stage polygon intersection using sf",
  s2_setting_restored = TRUE,
  overlap_handling = "All polygon assignments retained",
  reference_fields = c("fez", "gez")
)

saveRDS(
  list(
    classified_plots = classified,
    comparison = comparison,
    assignment_counts = assignment_counts,
    multiple_assignments = multiple_assignments,
    metadata = metadata
  ),
  output_rds
)

write.csv(classified, output_csv, row.names = FALSE, na = "")
write.csv(comparison, comparison_csv, row.names = FALSE, na = "")

# ------------------------------------------------------------
# 8. Report results
# ------------------------------------------------------------

cat("\n========== ECOLOGICAL CLASSIFICATION ==========\n")
cat("Input biomass plots:", nrow(spatial), "\n")
cat("Unique classified plots:", length(unique(classified$pltID)), "\n")
cat("Classification records:", nrow(classified), "\n")

cat("\n========== ECOLOGICAL ZONES ==========\n")
print(sort(table(classified$GEZ), decreasing = TRUE))

cat("\n========== FAO ECOZONES ==========\n")
print(sort(table(classified$FAO.ecozone), decreasing = TRUE))

cat("\n========== GEOGRAPHICAL REGIONS ==========\n")
print(sort(table(classified$ZONE), decreasing = TRUE))

cat("\n========== INVENTORY COMPARISON ==========\n")
cat("Exact FEZ matches:", sum(comparison$fez_match), "\n")
cat("Exact GEZ matches:", sum(comparison$gez_match), "\n")
cat("Both classifications match:", sum(comparison$both_match), "\n")
cat("Comparison records:", nrow(comparison), "\n")

cat("\n========== MULTIPLE ASSIGNMENTS ==========\n")
cat("Plots with multiple assignments:", nrow(multiple_assignments), "\n")

if (nrow(multiple_assignments) > 0) {
  print(multiple_assignments)
}

cat("\n========== CLASSIFICATION OUTPUTS ==========\n")
cat("RDS:", output_rds, "\n")
cat("Classification CSV:", output_csv, "\n")
cat("Comparison CSV:", comparison_csv, "\n")

cat("\nEcological classification completed.\n")