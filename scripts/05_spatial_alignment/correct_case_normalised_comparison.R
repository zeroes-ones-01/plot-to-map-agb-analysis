# ============================================================
# Case-normalised ecological classification comparison
# ============================================================
#
# Purpose:
# Recalculate FEZ and GEZ agreement flags using
# case-insensitive, whitespace-trimmed string comparisons.
#
# Input:
# data/interim/plot_ecological_classification_comparison.csv
#
# Output:
# data/interim/plot_ecological_classification_comparison_case_normalised.csv
#
# The original input and classification outputs are preserved.
# ============================================================

# Resolve the project root from this script's location.
script_argument <- grep(
  "^--file=",
  commandArgs(trailingOnly = FALSE),
  value = TRUE
)

if (length(script_argument) != 1) {
  stop("Unable to resolve the executing script path.")
}

script_path <- normalizePath(
  sub("^--file=", "", script_argument),
  winslash = "/",
  mustWork = TRUE
)

project_root <- normalizePath(
  file.path(
    dirname(script_path),
    "..",
    ".."
  ),
  winslash = "/",
  mustWork = TRUE
)

input_file <- file.path(
  project_root,
  "data",
  "interim",
  "plot_ecological_classification_comparison.csv"
)

output_file <- file.path(
  project_root,
  "data",
  "interim",
  "plot_ecological_classification_comparison_case_normalised.csv"
)

# Protect existing files.
if (!file.exists(input_file)) {
  stop("Original comparison CSV not found.")
}

if (file.exists(output_file)) {
  stop("Corrected output already exists. No file was overwritten.")
}

# Import the original comparison data.
comparison <- read.csv(
  input_file,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

required_columns <- c(
  "FAO.ecozone",
  "GEZ",
  "reference_fez",
  "reference_gez"
)

if (!all(required_columns %in% names(comparison))) {
  stop("Required ecological classification fields are missing.")
}

if (nrow(comparison) != 96) {
  stop("Unexpected number of plot records. Expected 96.")
}

# Recalculate agreement flags using normalised text comparisons.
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

# Export to a separate file.
write.csv(
  comparison,
  output_file,
  row.names = FALSE,
  na = ""
)

# Independently verify the exported file.
verified <- read.csv(
  output_file,
  stringsAsFactors = FALSE,
  check.names = FALSE
)

if (nrow(verified) != 96 ||
    sum(verified$fez_match, na.rm = TRUE) != 55 ||
    sum(verified$gez_match, na.rm = TRUE) != 96 ||
    sum(verified$both_match, na.rm = TRUE) != 55) {
  stop("Corrected output verification failed.")
}

cat("\nCase-normalised comparison: PASS\n")
cat("Plot records:", nrow(verified), "\n")
cat("FEZ matches:", sum(verified$fez_match), "\n")
cat("FEZ discrepancies:", sum(!verified$fez_match), "\n")
cat("GEZ matches:", sum(verified$gez_match), "\n")
cat("GEZ discrepancies:", sum(!verified$gez_match), "\n")
cat("Joint matches:", sum(verified$both_match), "\n")
cat("Joint discrepancies:", sum(!verified$both_match), "\n")
cat("Output:", output_file, "\n")
