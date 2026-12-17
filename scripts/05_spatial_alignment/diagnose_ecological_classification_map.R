library(sf)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

source_data <- file.path(
  project,
  "data/working_inputs"
)

classification <- readRDS(
  file.path(
    project,
    "data/interim/plot_biomass_ecological_classification.rds"
  )
)

classified <- classification$classified_plots

plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

eco <- st_read(
  file.path(source_data, "eco_zone.shp"),
  quiet = TRUE
)

old_s2 <- sf_use_s2()
sf_use_s2(FALSE)

plot_bbox <- st_bbox(plots)

plot_bbox[c("xmin", "xmax")] <-
  plot_bbox[c("xmin", "xmax")] + c(-0.15, 0.15)

plot_bbox[c("ymin", "ymax")] <-
  plot_bbox[c("ymin", "ymax")] + c(-0.15, 0.15)

eco_local <- st_crop(eco, plot_bbox)

sf_use_s2(old_s2)

output <- file.path(
  project,
  "results/figures/ecological_classification_spatial_diagnostic.png"
)

dir.create(
  dirname(output),
  recursive = TRUE,
  showWarnings = FALSE
)

png(
  filename = output,
  width = 2400,
  height = 1800,
  res = 240
)

par(
  mar = c(4.5, 4.5, 4, 2),
  xaxs = "i",
  yaxs = "i"
)

plot(
  st_geometry(eco_local),
  col = "grey92",
  border = "grey55",
  axes = TRUE,
  main = "Plot locations and ecological-zone classification",
  xlab = "Longitude",
  ylab = "Latitude"
)

plot(
  st_geometry(plots[plots$FAO.ecozone == "Tropical rainforest", ]),
  add = TRUE,
  pch = 21,
  bg = "#238B45",
  col = "black",
  cex = 1.1
)

plot(
  st_geometry(plots[plots$FAO.ecozone == "Tropical dry forest", ]),
  add = TRUE,
  pch = 21,
  bg = "#F28E2B",
  col = "black",
  cex = 1.1
)

plot(
  st_geometry(plots[plots$FAO.ecozone == "Tropical shrubland", ]),
  add = TRUE,
  pch = 21,
  bg = "#756BB1",
  col = "black",
  cex = 1.1
)

legend(
  "bottomleft",
  legend = c(
    "Tropical rainforest (55)",
    "Tropical dry forest (33)",
    "Tropical shrubland (8)"
  ),
  pch = 21,
  pt.bg = c("#238B45", "#F28E2B", "#756BB1"),
  col = "black",
  bty = "n",
  cex = 0.9
)

dev.off()

cat("\n========== MAP OUTPUT ==========\n")
cat(output, "\n")
cat("Plots mapped:", nrow(plots), "\n")
cat("Ecological polygons displayed:", nrow(eco_local), "\n")