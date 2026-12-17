build_plot_level_table <- function(plotTree, xy, mc) {

  required_tree <- c("id", "size", "year")
  required_xy <- c("id", "x", "y")

  if (!all(required_tree %in% names(plotTree))) {
    stop("Required tree columns are missing.")
  }

  if (!all(required_xy %in% names(xy))) {
    stop("Required coordinate columns are missing.")
  }

  if (is.null(names(mc)) || any(names(mc) == "")) {
    stop("Monte Carlo results must have named plot IDs.")
  }

  agb <- sapply(mc, function(x) x[[1]])
  sd <- sapply(mc, function(x) x[[3]])

  names(agb) <- names(mc)
  names(sd) <- names(mc)

  plot_metadata <- aggregate(
    cbind(size, year) ~ id,
    data = plotTree,
    FUN = mean
  )

  plot_coordinates <- unique(xy[, c("id", "x", "y")])

  if (anyDuplicated(plot_coordinates$id)) {
    stop("Some plot IDs have multiple coordinate records.")
  }

  if (!setequal(plot_metadata$id, plot_coordinates$id)) {
    stop("Tree and coordinate plot IDs do not match.")
  }

  if (!setequal(plot_metadata$id, names(agb))) {
    stop("Biomass result IDs do not match tree plot IDs.")
  }

  if (!setequal(names(agb), names(sd))) {
    stop("Biomass and uncertainty result IDs do not match.")
  }

  plotHa <- merge(
    plot_metadata,
    plot_coordinates,
    by = "id",
    all = FALSE,
    sort = TRUE
  )

  agb_index <- match(plotHa$id, names(agb))
  sd_index <- match(plotHa$id, names(sd))

  plotHa$agb <- unname(agb[agb_index])
  plotHa$sd <- unname(sd[sd_index])

  plotHa$size <- plotHa$size / 10000

  plotHa <- plotHa[
    , c("id", "x", "y", "size", "year", "agb", "sd")
  ]

  names(plotHa) <- c(
    "pltID",
    "POINT_X",
    "POINT_Y",
    "SIZE_HA",
    "AVG_YEAR",
    "AGB_T_HA",
    "sdTree"
  )

  rownames(plotHa) <- NULL

  return(plotHa)
}
