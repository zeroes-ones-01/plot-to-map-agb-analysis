# ============================================================
# Prepare tree-level data for above-ground biomass estimation
# ============================================================

library(BIOMASS)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

input_file <- file.path(
  project, "data/working_inputs/SampleTree.csv"
)

output_dir <- file.path(
  project, "data/interim"
)

output_file <- file.path(
  output_dir, "plot_trees_with_wood_density.rds"
)

# ------------------------------------------------------------
# 1. Validate paths and prevent accidental overwriting
# ------------------------------------------------------------

if (!file.exists(input_file)) {
  stop("Input file does not exist: ", input_file)
}

if (!dir.exists(output_dir)) {
  dir.create(output_dir, recursive = TRUE)
}

if (file.exists(output_file)) {
  stop(
    "Output already exists. No file was overwritten: ",
    output_file
  )
}

# ------------------------------------------------------------
# 2. Load and filter tree observations
# ------------------------------------------------------------

trees <- read.csv(
  input_file,
  stringsAsFactors = FALSE
)

required_columns <- c(
  "id", "genus", "species", "diameter",
  "size", "fez", "gez", "year"
)

if (!all(required_columns %in% names(trees))) {
  stop("The input dataset is missing required columns.")
}

trees$tree_row_id <- seq_len(nrow(trees))

trees <- subset(trees, diameter >= 10)

if (nrow(trees) == 0) {
  stop("No tree records remain after diameter filtering.")
}

if (anyNA(trees$id) ||
    anyNA(trees$genus) ||
    anyNA(trees$species) ||
    anyNA(trees$diameter)) {
  stop("Missing values detected in essential tree fields.")
}

cat("\n========== 1. TREE DATA ==========\n")
cat("Eligible tree records:", nrow(trees), "\n")
cat("Unique plots:", length(unique(trees$id)), "\n")
cat("Diameter threshold: 10 cm\n")

# ------------------------------------------------------------
# 3. Correct taxonomy
# ------------------------------------------------------------

cat("\n========== 2. TAXONOMIC CORRECTION ==========\n")

tax <- correctTaxo(
  genus = trees$genus,
  species = trees$species
)

if (nrow(tax) != nrow(trees) ||
    length(tax$genusCorrected) != nrow(trees) ||
    length(tax$speciesCorrected) != nrow(trees)) {
  stop("Taxonomic results do not align with tree records.")
}

trees$genus_original <- trees$genus
trees$species_original <- trees$species

trees$genus_corrected <- tax$genusCorrected
trees$species_corrected <- tax$speciesCorrected

if (anyNA(trees$genus_corrected) ||
    anyNA(trees$species_corrected)) {
  stop("Missing corrected taxonomic values detected.")
}

cat("Taxonomic records:", nrow(tax), "\n")
cat("Corrected genus/species fields: validated\n")

# ------------------------------------------------------------
# 4. Retrieve wood density
# ------------------------------------------------------------

cat("\n========== 3. WOOD DENSITY ==========\n")

wd <- getWoodDensity(
  genus = trees$genus_corrected,
  species = trees$species_corrected,
  stand = trees$id,
  region = "World"
)

if (nrow(wd) != nrow(trees)) {
  stop("Wood-density results do not align with tree records.")
}

if (!all(c("meanWD", "sdWD") %in% names(wd))) {
  stop("Expected wood-density columns are missing.")
}

trees$wd <- wd$meanWD
trees$sd.wd <- wd$sdWD

if (anyNA(trees$wd) ||
    anyNA(trees$sd.wd) ||
    any(!is.finite(trees$wd)) ||
    any(!is.finite(trees$sd.wd)) ||
    any(trees$wd <= 0) ||
    any(trees$sd.wd < 0)) {
  stop("Invalid wood-density values detected.")
}

cat("Wood-density records:", nrow(wd), "\n")
cat("Missing meanWD:", sum(is.na(trees$wd)), "\n")
cat("Missing sdWD:", sum(is.na(trees$sd.wd)), "\n")

# ------------------------------------------------------------
# 5. Validate plot-level consistency
# ------------------------------------------------------------

plot_counts <- table(trees$id)

plot_metadata_check <- aggregate(
  cbind(size, year) ~ id,
  data = trees,
  FUN = function(x) length(unique(x))
)

if (any(plot_metadata_check$size != 1) ||
    any(plot_metadata_check$year != 1)) {
  stop("Some plots have inconsistent size or year values.")
}

if (anyDuplicated(trees$tree_row_id)) {
  stop("Tree row identifiers are not unique.")
}

# ------------------------------------------------------------
# 6. Assemble provenance metadata
# ------------------------------------------------------------

metadata <- list(
  preparation_date = Sys.time(),
  source_file = input_file,
  diameter_threshold_cm = 10,
  input_tree_records = length(
    read.csv(input_file, stringsAsFactors = FALSE)$id
  ),
  retained_tree_records = nrow(trees),
  excluded_tree_records = length(
    read.csv(input_file, stringsAsFactors = FALSE)$id
  ) - nrow(trees),
  unique_plot_count = length(unique(trees$id)),
  plot_tree_record_counts = plot_counts,
  biomass_package_version = as.character(
    packageVersion("BIOMASS")
  ),
  r_version = R.version.string,
  taxonomy_lookup_rows = nrow(tax),
  wood_density_lookup_rows = nrow(wd)
)

prepared_data <- list(
  trees = trees,
  taxonomy_lookup = tax,
  wood_density_lookup = wd,
  metadata = metadata
)

# ------------------------------------------------------------
# 7. Save prepared data
# ------------------------------------------------------------

temporary_file <- paste0(output_file, ".tmp")

saveRDS(
  prepared_data,
  file = temporary_file,
  version = 3
)

if (!file.rename(temporary_file, output_file)) {
  unlink(temporary_file)
  stop("Could not move temporary output to final destination.")
}

cat("\n========== 4. SAVED OUTPUT ==========\n")
cat("File:", output_file, "\n")
cat("Prepared tree records:", nrow(trees), "\n")
cat("Unique plots:", length(unique(trees$id)), "\n")
cat("BIOMASS version:", metadata$biomass_package_version, "\n")
cat("Preparation completed successfully.\n")