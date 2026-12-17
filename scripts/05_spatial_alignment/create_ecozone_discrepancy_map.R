library(sf)

project <- "C:/Users/MR/Documents/plot-to-map-agb-validation"

# ============================================================
# 1. LOAD EXISTING INPUTS
# ============================================================

classification <- readRDS(
  file.path(
    project,
    "data/interim/plot_biomass_ecological_classification.rds"
  )
)

classified <- classification$classified_plots

discrepancies <- read.csv(
  file.path(
    project,
    "results/tables/ecozone_discrepancy_boundary_distances.csv"
  ),
  stringsAsFactors = FALSE
)

eco <- st_read(
  file.path(project, "data/working_inputs/eco_zone.shp"),
  quiet = TRUE
)

# ============================================================
# 2. CLASSIFY THE 96 PLOT RECORDS FOR MAPPING
# ============================================================

classified$pltID <- as.character(classified$pltID)
discrepancies$pltID <- as.character(discrepancies$pltID)

if (anyDuplicated(classified$pltID)) {
  stop("Duplicate plot IDs in classification data.")
}

if (anyDuplicated(discrepancies$pltID)) {
  stop("Duplicate plot IDs in discrepancy data.")
}

discrepancy_index <- match(
  classified$pltID,
  discrepancies$pltID
)

discrepancy_class <- discrepancies$polygon_FEZ[
  discrepancy_index
]

classified$map_category <- "Matching rainforest"

dry_index <- which(
  !is.na(discrepancy_class) &
    discrepancy_class == "Tropical dry forest"
)

shrub_index <- which(
  !is.na(discrepancy_class) &
    discrepancy_class == "Tropical shrubland"
)

classified$map_category[dry_index] <- "Dry forest discrepancy"
classified$map_category[shrub_index] <- "Shrubland discrepancy"

category_counts <- table(
  factor(
    classified$map_category,
    levels = c(
      "Matching rainforest",
      "Dry forest discrepancy",
      "Shrubland discrepancy"
    )
  )
)

cat("\n========== PLOT CATEGORY VALIDATION ==========\n")
print(category_counts)

if (nrow(classified) != 96 ||
    category_counts["Matching rainforest"] != 55 ||
    category_counts["Dry forest discrepancy"] != 33 ||
    category_counts["Shrubland discrepancy"] != 8) {
  stop("Plot counts do not match the previous discrepancy audit.")
}

# ============================================================
# 3. CONVERT PLOTS TO SPATIAL POINTS
# ============================================================

plots <- st_as_sf(
  classified,
  coords = c("POINT_X", "POINT_Y"),
  crs = 4326,
  remove = FALSE
)

# ============================================================
# 4. CROP ECOLOGICAL ZONES TO THE STUDY AREA
# ============================================================

plot_bbox <- st_bbox(plots)

buffer_degrees <- 0.25

local_bbox <- st_bbox(
  c(
    xmin = unname(plot_bbox["xmin"]) - buffer_degrees,
    ymin = unname(plot_bbox["ymin"]) - buffer_degrees,
    xmax = unname(plot_bbox["xmax"]) + buffer_degrees,
    ymax = unname(plot_bbox["ymax"]) + buffer_degrees
  ),
  crs = st_crs(eco)
)

old_s2 <- sf_use_s2(FALSE)

eco_local <- st_crop(eco, local_bbox)

sf_use_s2(old_s2)

relevant_zones <- c(
  "Tropical rainforest",
  "Tropical dry forest",
  "Tropical shrubland",
  "Tropical mountain system"
)

eco_local <- eco_local[
  eco_local$GEZ_TERM %in% relevant_zones,
]

if (!setequal(unique(eco_local$GEZ_TERM), relevant_zones)) {
  stop("The four expected local ecological zones were not all found.")
}

# Project both layers into UTM Zone 43N.
eco_projected <- st_transform(eco_local, 32643)
plots_projected <- st_transform(plots, 32643)

if (any(!st_is_valid(eco_projected))) {
  stop("Invalid geometry found in the local ecological-zone polygons.")
}

# ============================================================
# 5. DEFINE MAP SYMBOLS
# ============================================================

zone_colours <- c(
  "Tropical rainforest" = "#A8C99A",
  "Tropical dry forest" = "#E8C27A",
  "Tropical shrubland" = "#C6A4D8",
  "Tropical mountain system" = "#D9D9D9"
)

point_colours <- c(
  "Matching rainforest" = "#176B3A",
  "Dry forest discrepancy" = "#D97706",
  "Shrubland discrepancy" = "#713B91"
)

point_symbols <- c(
  "Matching rainforest" = 21,
  "Dry forest discrepancy" = 24,
  "Shrubland discrepancy" = 22
)

# ============================================================
# 6. DEFINE MAP EXTENT
# ============================================================

plot_bbox_projected <- st_bbox(plots_projected)

dx <- as.numeric(
  plot_bbox_projected["xmax"] -
    plot_bbox_projected["xmin"]
)

dy <- as.numeric(
  plot_bbox_projected["ymax"] -
    plot_bbox_projected["ymin"]
)

xlim <- c(
  as.numeric(plot_bbox_projected["xmin"]) - 0.12 * dx,
  as.numeric(plot_bbox_projected["xmax"]) + 0.90 * dx
)

ylim <- c(
  as.numeric(plot_bbox_projected["ymin"]) - 0.12 * dy,
  as.numeric(plot_bbox_projected["ymax"]) + 0.12 * dy
)

# ============================================================
# 7. DRAW MAP
# ============================================================

draw_map <- function() {

  par(
    mar = c(5, 5, 4.5, 2),
    xpd = FALSE,
    ps = 12,
    cex = 1,
    family = "sans"
  )

  polygon_colours <- unname(
    zone_colours[eco_projected$GEZ_TERM]
  )

  plot(
    st_geometry(eco_projected),
    col = polygon_colours,
    border = "grey35",
    lwd = 0.8,
    xlim = xlim,
    ylim = ylim,
    asp = 1,
    axes = TRUE,
    xlab = "Easting (m) - UTM Zone 43N",
    ylab = "Northing (m) - UTM Zone 43N",
    main = "Ecological-zone classification discrepancies",
    cex.main = 1,
    cex.lab = 1,
    cex.axis = 1
  )

  for (category in names(point_symbols)) {

    index <- which(
      classified$map_category == category
    )

    plot(
      st_geometry(plots_projected[index, ]),
      add = TRUE,
      pch = point_symbols[category],
      bg = point_colours[category],
      col = "black",
      cex = 1.05,
      lwd = 0.7
    )
  }

  # North arrow.
  # North arrow: dedicated margin outside mapped features.
  arrow_x <- xlim[2] - 0.16 * diff(xlim)
  arrow_y <- ylim[2] - 0.075 * diff(ylim)

  arrows(
    arrow_x,
    arrow_y - 0.018 * diff(ylim),
    arrow_x,
    arrow_y + 0.018 * diff(ylim),
    length = 0.16,
    lwd = 2,
    col = "black"
  )

  text(
    arrow_x,
    arrow_y + 0.032 * diff(ylim),
    "N",
    font = 2,
    cex = 1
  )

  # 10 km scale bar.
  scale_x <- xlim[1] + 0.07 * diff(xlim)
  scale_y <- ylim[1] + 0.08 * diff(ylim)

  segments(
    scale_x,
    scale_y,
    scale_x + 10000,
    scale_y,
    lwd = 3
  )

  segments(
    scale_x,
    scale_y - 700,
    scale_x,
    scale_y + 700,
    lwd = 2
  )

  segments(
    scale_x + 10000,
    scale_y - 700,
    scale_x + 10000,
    scale_y + 700,
    lwd = 2
  )

  text(
    scale_x,
    scale_y + 1800,
    "0",
    cex = 1
  )

  text(
    scale_x + 10000,
    scale_y + 1800,
    "10 km",
    cex = 1
  )

  # ----------------------------------------------------------
  # Ecological-zone legend
  # ----------------------------------------------------------

  legend(
    x = xlim[2] - 0.29 * diff(xlim),
    y = ylim[2] - 0.13 * diff(ylim),
    legend = names(zone_colours),
    fill = unname(zone_colours),
    border = "grey30",
    title = "Ecological zones",
    bty = "o",
    bg = "white",
    box.col = "grey40",
    box.lwd = 0.7,
    xjust = 0,
    yjust = 1,
    cex = 1,
    text.width = 0.24 * diff(xlim)
  )

  # ----------------------------------------------------------
  # Inventory-plot legend
  # ----------------------------------------------------------

  legend(
    x = xlim[2] - 0.29 * diff(xlim),
    y = ylim[2] - 0.39 * diff(ylim),
    legend = names(point_colours),
    pch = unname(point_symbols),
    pt.bg = unname(point_colours),
    col = "black",
    title = "Inventory plots",
    bty = "o",
    bg = "white",
    box.col = "grey40",
    box.lwd = 0.7,
    xjust = 0,
    yjust = 1,
    cex = 1,
    text.width = 0.24 * diff(xlim),
    pt.cex = 1.05
  )
  mtext(
    "Source: PlotToMap tutorial data; inventory plot coordinates and ecological-zone polygons",
    side = 1,
    line = 3.5,
    cex = 1
  )
}

# ============================================================
# 8. EXPORT MAP FILES
# ============================================================

map_dir <- file.path(project, "results/maps")

dir.create(
  map_dir,
  recursive = TRUE,
  showWarnings = FALSE
)

png_file <- file.path(
  map_dir,
  "ecozone_discrepancy_map.png"
)

pdf_file <- file.path(
  map_dir,
  "ecozone_discrepancy_map.pdf"
)

png(
  filename = png_file,
  width = 3600,
  height = 2800,
  res = 300
)

draw_map()
dev.off()

pdf(
  file = pdf_file,
  width = 12,
  height = 9
)

draw_map()
dev.off()

# ============================================================
# 9. VERIFY EXPORTS
# ============================================================

cat("\n========== MAP EXPORT VALIDATION ==========\n")

cat("PNG exists:", file.exists(png_file), "\n")
cat("PDF exists:", file.exists(pdf_file), "\n")

if (!file.exists(png_file) || !file.exists(pdf_file)) {
  stop("Map export failed.")
}

cat("PNG size:", file.info(png_file)$size, "bytes\n")
cat("PDF size:", file.info(pdf_file)$size, "bytes\n")

cat("\nMap files successfully exported.\n")