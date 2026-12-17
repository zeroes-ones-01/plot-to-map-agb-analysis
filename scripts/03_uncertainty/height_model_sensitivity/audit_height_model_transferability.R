suppressPackageStartupMessages(library(BIOMASS))

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

tree_file <- file.path(
  project,
  "data/interim/plot_trees_with_wood_density.rds"
)

cat("\n========== 1. LOAD REFERENCE AND STUDY DATA ==========\n")

prepared <- readRDS(tree_file)
study <- prepared$trees

data("NouraguesHD", package = "BIOMASS")

reference <- NouraguesHD

cat("\nReference dataset dimensions:\n")
print(dim(reference))

cat("\nReference dataset fields:\n")
print(names(reference))

cat("\nStudy dataset dimensions:\n")
print(dim(study))

cat("\n========== 2. DIAMETER RANGE COMPARISON ==========\n")

ref_D <- reference$D[
  is.finite(reference$D) & reference$D > 0
]

study_D <- study$diameter[
  is.finite(study$diameter) & study$diameter > 0
]

cat("\nReference diameter summary (cm):\n")
print(summary(ref_D))

cat("\nStudy diameter summary (cm):\n")
print(summary(study_D))

cat("\nReference diameter quantiles:\n")
print(quantile(
  ref_D,
  probs = c(0, 0.01, 0.05, 0.25, 0.50, 0.75, 0.90, 0.95, 0.99, 1),
  na.rm = TRUE
))

cat("\nStudy diameter quantiles:\n")
print(quantile(
  study_D,
  probs = c(0, 0.01, 0.05, 0.25, 0.50, 0.75, 0.90, 0.95, 0.99, 1),
  na.rm = TRUE
))

cat("\n========== 3. EXTRAPOLATION AUDIT ==========\n")

ref_min <- min(ref_D)
ref_max <- max(ref_D)

below <- study_D < ref_min
above <- study_D > ref_max
inside <- !below & !above

extrapolation <- data.frame(
  category = c(
    "Below reference range",
    "Within reference range",
    "Above reference range"
  ),
  trees = c(
    sum(below),
    sum(inside),
    sum(above)
  )
)

extrapolation$percentage <- 
  100 * extrapolation$trees / length(study_D)

print(extrapolation, row.names = FALSE)

cat("\nReference diameter range:\n")
cat(ref_min, "to", ref_max, "cm\n")

cat("\nStudy diameter range:\n")
cat(min(study_D), "to", max(study_D), "cm\n")

cat("\n========== 4. RECONSTRUCT WEIGHTED WEIBULL MODEL ==========\n")

HDmodel_check <- BIOMASS::modelHD(
  D = reference$D,
  H = reference$H,
  method = "weibull",
  useWeight = TRUE
)

cat("\nFitted model method:\n")
print(HDmodel_check$method)

cat("\nFitted model coefficients:\n")
print(HDmodel_check$model$m$getPars())

cat("\nModel residual standard error:\n")
print(HDmodel_check$RSE)

cat("\nModel weighting:\n")
print(HDmodel_check$weighted)

cat("\nReference input diameter range recorded by model:\n")
print(range(HDmodel_check$input$D, na.rm = TRUE))

cat("\nReference input height range recorded by model:\n")
print(range(HDmodel_check$input$H, na.rm = TRUE))

cat("\n========== 5. INTERPRETATION FLAGS ==========\n")

cat(
  "\nStudy trees outside reference diameter range:",
  sum(below | above),
  "of",
  length(study_D),
  "\n"
)

cat(
  "Percentage outside reference diameter range:",
  round(100 * mean(below | above), 3),
  "%\n"
)

cat(
  "\nThis is a diameter-support diagnostic, not a validation",
  "of height predictions or biomass estimates.\n"
)

cat("\nRead-only transferability audit completed.\n")