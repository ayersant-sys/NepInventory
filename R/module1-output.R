# Internal output helpers for Module 1.

.m1_collect_tables <- function(analyses) {
  tables <- list()

  add_table <- function(name, value) {
    if (is.data.frame(value)) tables[[name]] <<- value
  }

  for (nm in names(analyses)) {
    a <- analyses[[nm]]

    if (!is.null(a$result)) {
      if (is.data.frame(a$result)) {
        add_table(paste0(nm, "_summary"), a$result)
      } else if (is.list(a$result)) {
        for (sub in names(a$result)) {
          add_table(paste0(nm, "_", sub), a$result[[sub]])
        }
      }
    }

    if (!is.null(a$plot_data)) {
      if (is.data.frame(a$plot_data)) {
        add_table(paste0(nm, "_plot_data"), a$plot_data)
      } else if (is.list(a$plot_data)) {
        for (sub in names(a$plot_data)) {
          add_table(paste0(nm, "_plot_data_", sub), a$plot_data[[sub]])
        }
      }
    }

    if (!is.null(a$dbh_classes) && is.data.frame(a$dbh_classes)) {
      add_table(paste0(nm, "_dbh_classes"), a$dbh_classes)
    }
  }

  tables
}

.m1_collect_figure_data <- function(analyses) {
  out <- list()
  for (nm in names(analyses)) {
    z <- analyses[[nm]]$figure_data
    if (!is.null(z)) out[[nm]] <- z
  }
  out
}

.m1_results_text <- function(analyses, skipped = character(0)) {
  txt <- character(0)
  for (nm in names(analyses)) {
    z <- analyses[[nm]]$interpretation
    if (length(z) && !is.na(z[1]) && nzchar(z[1])) {
      label <- gsub("_", " ", nm, fixed = TRUE)
      txt <- c(txt, paste0(tools::toTitleCase(label), ": ", z[1]))
    }
  }

  if (length(skipped)) {
    skip_txt <- paste(
      paste0(gsub("_", " ", names(skipped), fixed = TRUE), " (", unname(skipped), ")"),
      collapse = "; "
    )
    txt <- c(txt, paste0("Not generated: ", skip_txt, "."))
  }

  txt
}

.m1_figure_specs <- function(analyses) {
  specs <- list()

  pick_taxon <- function(z) {
    candidates <- c("species_name", "genus", "family")
    candidates[candidates %in% names(z)][1]
  }

  if (!is.null(analyses$composition$figure_data)) {
    z <- analyses$composition$figure_data
    taxon <- pick_taxon(z)
    if (length(taxon) && "relative_abundance_pct" %in% names(z)) {
      specs$composition <- list(type = "bar", data = z, x = taxon,
                                y = "relative_abundance_pct",
                                xlab = "Taxon", ylab = "Relative abundance (%)",
                                title = "Forest composition")
    }
  }

  if (!is.null(analyses$density$figure_data)) {
    z <- analyses$density$figure_data
    taxon <- pick_taxon(z)
    if (length(taxon) && "mean_density_ha" %in% names(z)) {
      specs$density <- list(type = "bar", data = z, x = taxon,
                            y = "mean_density_ha",
                            xlab = "Taxon", ylab = "Density (stems/ha)",
                            title = "Forest density")
    }
  }

  if (!is.null(analyses$frequency$figure_data)) {
    z <- analyses$frequency$figure_data
    taxon <- pick_taxon(z)
    if (length(taxon) && "frequency_pct" %in% names(z)) {
      specs$frequency <- list(type = "bar", data = z, x = taxon,
                              y = "frequency_pct",
                              xlab = "Taxon", ylab = "Frequency (%)",
                              title = "Forest frequency")
    }
  }

  if (!is.null(analyses$basal_area$figure_data)) {
    z <- analyses$basal_area$figure_data
    taxon <- pick_taxon(z)
    if (length(taxon) && "mean_basal_area_ha" %in% names(z)) {
      specs$basal_area <- list(type = "bar", data = z, x = taxon,
                               y = "mean_basal_area_ha",
                               xlab = "Taxon", ylab = "Basal area (m2/ha)",
                               title = "Basal area")
    }
  }

  if (!is.null(analyses$ivi$figure_data)) {
    z <- analyses$ivi$figure_data
    taxon <- pick_taxon(z)
    if (length(taxon) && "ivi" %in% names(z)) {
      specs$ivi <- list(type = "bar", data = z, x = taxon,
                        y = "ivi", xlab = "Taxon", ylab = "IVI",
                        title = "Importance value index")
    }
  }

  if (!is.null(analyses$stand_structure$dbh_classes)) {
    z <- analyses$stand_structure$dbh_classes
    class_col <- c("dbh_class", "DBH_class", "class")[c("dbh_class", "DBH_class", "class") %in% names(z)][1]
    count_col <- c("stem_count", "count", "n", "stems")[c("stem_count", "count", "n", "stems") %in% names(z)][1]
    if (!is.na(class_col) && !is.na(count_col)) {
      specs$dbh_structure <- list(type = "bar", data = z, x = class_col,
                                  y = count_col, xlab = "DBH class",
                                  ylab = "Count", title = "DBH structure")
    }
  }

  specs
}

#' Plot Module 1 results in R
#'
#' Draw a basic bar chart from the results of \code{structure_analysis()}.
#' This is an optional R-based alternative to the graphical interface;
#' it uses previously calculated values and does not rerun the analysis.
#'
#' @param x A \code{forest_structure_analysis} object returned by \code{structure_analysis()}.
#' @param which A single character string identifying the figure to draw. Defaults to
#' \code{NULL}, which selects the first available figure. See Details for the
#' supported names.
#' @param ... Additional graphical arguments passed to \code{graphics::barplot()},
#' such as \code{col} or \code{cex.names}.
#' @return Invisibly returns the list containing the selected figure specification.
#' @details
#' The available figure names depend on the input data and completed analysis
#' components. Use \code{names(x$figure_specs)} to inspect them before plotting.
#'
#' \describe{
#'   \item{\code{"composition"}}{Relative species or taxon abundance (\%).}
#'   \item{\code{"density"}}{Mean density (stems/ha).}
#'   \item{\code{"frequency"}}{Plot occupancy frequency (\%).}
#'   \item{\code{"basal_area"}}{Mean basal area (m2/ha).}
#'   \item{\code{"ivi"}}{Importance Value Index (0--300).}
#'   \item{\code{"dbh_structure"}}{Observed stem counts by DBH class, when available.}
#' }
#'
#' Not all figures are available for every dataset. If the requested figure
#' is unavailable, select one of the names returned by
#' \code{names(x$figure_specs)}. If this is empty, inspect \code{x$skipped}
#' and the input data for missing measurements or unsupported analyses.
#'
#' The method uses \code{graphics::barplot()} and draws one basic bar chart
#' at a time. It does not currently provide dedicated diversity or regeneration
#' charts or automatically separate groups into panels. For grouped inventories,
#' use the GUI visualizations or the underlying result tables when group-specific
#' interpretation is required. The exact plot-source data and figure specifications
#' are retained in \code{x$figure_data} and \code{x$figure_specs}.
#' @examples
#' \dontrun{
#' # Example inventory: three measured stems across two plots
#' d <- data.frame(
#'   plot_id = c("P1", "P1", "P2"),
#'   species_name = c("Sal", "Schima", "Sal"),
#'   plant_category = "Tree",
#'   count = 1,
#'   sample_plot_size_m2 = 500,
#'   dbh_cm = c(25, 18, 30)
#' )
#'
#' res <- structure_analysis(d)
#'
#' # Inspect the figures that can be drawn
#' names(res$figure_specs)
#'
#' # Draw the first available figure
#' plot(res)
#'
#' # Draw a particular figure and customize its appearance
#' if (is.element("density", names(res$figure_specs))) {
#'   plot(res, which = "density", col = "forestgreen", cex.names = 0.8)
#' }
#'
#' if (is.element("basal_area", names(res$figure_specs))) {
#'   plot(res, which = "basal_area")
#' }
#' }
#' @export
plot.forest_structure_analysis <- function(x, which = NULL, ...) {
  specs <- x$figure_specs
  if (!length(specs)) stop("No Module 1 figures are available for this dataset.", call. = FALSE)

  if (is.null(which)) which <- names(specs)[1]
  if (!which %in% names(specs)) {
    stop(sprintf("Unknown figure `%s`. Available figures: %s.",
                 which, paste(names(specs), collapse = ", ")), call. = FALSE)
  }

  sp <- specs[[which]]
  z <- sp$data
  if (!identical(sp$type, "bar")) stop("Unsupported Module 1 figure type.", call. = FALSE)

  labels <- as.character(z[[sp$x]])
  values <- suppressWarnings(as.numeric(z[[sp$y]]))
  keep <- is.finite(values) & !is.na(labels)
  if (!any(keep)) stop("The selected figure has no plottable values.", call. = FALSE)

  graphics::barplot(
    height = values[keep],
    names.arg = labels[keep],
    las = 2,
    ylab = sp$ylab,
    xlab = sp$xlab,
    main = sp$title,
    ...
  )

  invisible(sp)
}
