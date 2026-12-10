#' Export clean Module 1 tables
#' @param x Module 1 result or inventory data.
#' @param file Output Excel path.
#' @param overwrite Whether to replace an existing file.
#' @return Invisibly, the output path.
#' @export
export_module1 <- function(x, file = "Module1_results.xlsx", overwrite = TRUE) {
  if (!requireNamespace("openxlsx", quietly = TRUE))
    stop("Install openxlsx to export Excel results.", call. = FALSE)
  if (!inherits(x, "forest_structure_analysis")) x <- structure_analysis(x)
  a <- x$analyses
  wb <- openxlsx::createWorkbook(creator = "NepInventory")
  header <- openxlsx::createStyle(textDecoration = "bold", border = "Bottom",
                                 borderColour = "#B0B0B0", wrapText = TRUE)
  decimal <- openxlsx::createStyle(numFmt = "0.00")
  integer <- openxlsx::createStyle(numFmt = "0")
  add <- function(sheet, z) {
    if (!is.data.frame(z) || !nrow(z) || !ncol(z)) return(invisible(NULL))
    z <- z[, !names(z) %in% c(".plot_key", ".plant_category"), drop = FALSE]
    names(z) <- gsub("_", " ", names(z), fixed = TRUE)
    names(z) <- sub("^species name$", "Species", names(z))
    names(z) <- sub("^plant category$", "Vegetation category", names(z))
    names(z) <- sub("^n plots$", "Plots", names(z))
    names(z) <- gsub("density ha", "density (stems/ha)", names(z), fixed = TRUE)
    names(z) <- gsub("basal area ha", "basal area (m2/ha)", names(z), fixed = TRUE)
    names(z) <- sub(" pct$", " (%)", names(z))
    openxlsx::addWorksheet(wb, sheet, gridLines = FALSE)
    openxlsx::writeData(wb, sheet, z, headerStyle = header, keepNA = FALSE)
    openxlsx::freezePane(wb, sheet, firstRow = TRUE)
    openxlsx::setColWidths(wb, sheet, seq_len(ncol(z)), widths = "auto")
    for (j in which(vapply(z, is.numeric, logical(1)))) {
      v <- z[[j]]
      st <- if (all(is.na(v) | v == trunc(v))) integer else decimal
      openxlsx::addStyle(wb, sheet, st, rows = seq_len(nrow(z)) + 1L,
                         cols = j, gridExpand = TRUE, stack = TRUE)
    }
    invisible(NULL)
  }
  combine <- function(z) {
    if (is.data.frame(z)) return(z)
    if (!is.list(z)) return(NULL)
    t <- z$total; s <- z$by_taxon
    if (!is.data.frame(t)) return(s)
    if (!is.data.frame(s)) return(t)
    t$species_name <- "Overall"
    cols <- union(names(s), names(t))
    for (nm in setdiff(cols, names(t))) t[[nm]] <- NA
    for (nm in setdiff(cols, names(s))) s[[nm]] <- NA
    rbind(s[cols], t[cols])
  }
  methods <- data.frame(
    Topic = c("Scope", "Density", "Basal area", "Relative measures", "Descriptive statistics",
              "Diameter classes", "Missing values", "Inference"),
    Method = c("Module 1: descriptive forest inventory analysis.",
      "Plot density = count x 10000 / sampled area (m2).",
      "Individual basal area = pi x DBH(cm)^2 / 40000; plot sum x 10000 / sampled area.",
      "Relative density and dominance = component / corresponding total x 100.",
      "Mean and sample SD across plots; SE = SD / sqrt(n); CV = 100 x SD / mean.",
      "Lower-inclusive intervals; final interval includes its upper boundary.",
      "Blank cells indicate unavailable or undefined values, not zero.",
      "Conventional descriptive SE assumes independent plots; design-based inference belongs to Module 3."))
  if (length(x$skipped)) methods <- rbind(methods, data.frame(
    Topic = paste("Unavailable:", names(x$skipped)), Method = unname(x$skipped)))
  add("01_Description", methods)
  openxlsx::setColWidths(wb, "01_Description", 2, widths = 100)
  openxlsx::addStyle(wb, "01_Description", openxlsx::createStyle(wrapText = TRUE),
                     rows = seq_len(nrow(methods)) + 1L, cols = 2, stack = TRUE)
  openxlsx::setRowHeights(wb, "01_Description", seq_len(nrow(methods)) + 1L, heights = 32)
  add("02_Tree_Level", a$basal_area$tree_data)
  add("03_Plot_Density", a$density$plot_data$total)
  add("04_Plot_Basal_Area", a$basal_area$plot_data$total)
  add("05_Composition", combine(a$composition$result))
  add("06_Density", combine(a$density$result))
  add("07_Frequency", combine(a$frequency$result))
  add("08_Basal_Area", combine(a$basal_area$result))
  ivi <- a$ivi$result
  if (is.data.frame(ivi) && "ivi" %in% names(ivi)) ivi <- ivi[!is.na(ivi$ivi), , drop = FALSE]
  add("09_IVI", ivi)
  add("10_Diversity", a$diversity$result)
  add("11_Plot_Diversity", a$diversity$plot_data)
  add("12_Stand_Structure", a$stand_structure$result)
  add("13_DBH_Classes", a$stand_structure$dbh_class_analysis$total$summary)
  add("14_DBH_Species", a$stand_structure$dbh_class_analysis$by_species$summary)
  add("15_Regeneration", combine(a$regeneration$result))
  openxlsx::saveWorkbook(wb, file, overwrite = overwrite)
  invisible(normalizePath(file, winslash = "/", mustWork = TRUE))
}
