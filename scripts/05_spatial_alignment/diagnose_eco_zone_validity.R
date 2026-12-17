library(sf)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

eco <- st_read(
  file.path(project, "data/working_inputs/eco_zone.shp"),
  quiet = TRUE
)

cat("\n========== ORIGINAL GEOMETRY ==========\n")
print(st_crs(eco))
cat("Features:", nrow(eco), "\n")

original_valid <- st_is_valid(eco)
original_reason <- st_is_valid(eco, reason = TRUE)

original_audit <- data.frame(
  feature = seq_len(nrow(eco)),
  GEZ_TERM = eco$GEZ_TERM,
  valid = original_valid,
  reason = original_reason
)

cat("\n========== ORIGINAL VALIDITY SUMMARY ==========\n")
print(table(original_audit$valid, useNA = "ifany"))

cat("\n========== ORIGINAL INVALID FEATURES ==========\n")
print(
  original_audit[
    is.na(original_audit$valid) | !original_audit$valid,
  ],
  row.names = FALSE
)

eco_projected <- st_transform(eco, 32643)

projected_valid <- st_is_valid(eco_projected)
projected_reason <- st_is_valid(
  eco_projected,
  reason = TRUE
)

projected_audit <- data.frame(
  feature = seq_len(nrow(eco_projected)),
  GEZ_TERM = eco_projected$GEZ_TERM,
  valid = projected_valid,
  reason = projected_reason
)

cat("\n========== PROJECTED VALIDITY SUMMARY ==========\n")
print(table(projected_audit$valid, useNA = "ifany"))

cat("\n========== PROJECTED INVALID FEATURES ==========\n")
print(
  projected_audit[
    is.na(projected_audit$valid) | !projected_audit$valid,
  ],
  row.names = FALSE
)

cat("\n========== CHANGE IN VALIDITY ==========\n")

comparison <- data.frame(
  feature = seq_len(nrow(eco)),
  GEZ_TERM = eco$GEZ_TERM,
  original_valid = original_valid,
  projected_valid = projected_valid
)

print(
  comparison[
    original_valid != projected_valid |
      is.na(original_valid) |
      is.na(projected_valid),
  ],
  row.names = FALSE
)

cat("\n========== AUDIT COMPLETE ==========\n")