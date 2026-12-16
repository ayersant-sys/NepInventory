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
  header <- openxlsx::createStyle(textDecoration = "bold", wrapText = FALSE,
                                 valign = "center", halign = "center")
  decimal <- openxlsx::createStyle(numFmt = "0.00")
  integer <- openxlsx::createStyle(numFmt = "0")
  fine <- openxlsx::createStyle(numFmt = "0.0000")
  add <- function(sheet, z) {
    if (!is.data.frame(z) || !nrow(z) || !ncol(z)) return(invisible(NULL))
    z <- z[, !names(z) %in% c(".plot_key", ".plant_category"), drop = FALSE]
    labels <- c(
      boundary_id = "Boundary ID", plot_id = "Plot ID", tree_id = "Tree ID", group_id = "Group",
      plant_category = "Category", species_name = "Species", genus = "Genus", family = "Family",
      count = "Stem Count", sample_plot_size_m2 = "Plot Area (m\u00b2)",
      dbh_cm = "DBH (cm)", height_m = "Height (m)",
      basal_area_m2_tree = "BA per Tree (m\u00b2)", basal_area_m2_record = "BA per Record (m\u00b2)",
      basal_area_m2 = "Plot BA (m\u00b2)", basal_area_ha = "BA (m\u00b2/ha)",
      density_ha = "Density (stems/ha)", n_plots = "Plots",
      abundance = "Abundance", relative_abundance_pct = "RA (%)",
      n_sampled_plots = "Sampled Plots", n_present_plots = "Occupied Plots",
      frequency_pct = "Frequency (%)", relative_frequency_pct = "RF (%)",
      mean_density_ha = "Mean Density (stems/ha)", sd_density_ha = "Density SD",
      se_density_ha = "Density SE", density_cv_pct = "Density CV (%)",
      mean_basal_area_ha = "Mean BA (m\u00b2/ha)", sd_basal_area_ha = "BA SD",
      se_basal_area_ha = "BA SE", basal_area_cv_pct = "BA CV (%)",
      cv_pct = "CV (%)", CV_pct = "CV (%)", N = "N", valid_plots = "Valid Plots", relative_density_pct = "RD (%)",
      relative_dominance_pct = "RDo (%)", relative_basal_area_pct = "Relative BA (%)",
      ivi = "IVI", dbh_class = "DBH Class (cm)",
      richness = "Richness", shannon = "Shannon", simpson = "Simpson", pielou = "Pielou",
      mean_richness = "Mean Richness", sd_richness = "Richness SD",
      mean_shannon = "Mean Shannon", sd_shannon = "Shannon SD",
      mean_simpson = "Mean Simpson", sd_simpson = "Simpson SD",
      mean_pielou = "Mean Pielou", sd_pielou = "Pielou SD",
      n_records = "Records", n_stems_dbh = "Stems with DBH",
      n_stems_height = "Stems with Height", mean_dbh_cm = "Mean DBH (cm)",
      median_dbh_cm = "Median DBH (cm)", qmd_cm = "QMD (cm)",
      mean_height_m = "Mean Height (m)", min_height_m = "Min Height (m)",
      max_height_m = "Max Height (m)")
    if (sheet %in% c("04_Species_Density", "09_Regeneration")) {
      labels["sd_density_ha"] <- "SD"; labels["se_density_ha"] <- "SE"
    }
    if (sheet == "05_Species_Basal_Area") {
      labels["sd_basal_area_ha"] <- "SD"; labels["se_basal_area_ha"] <- "SE"
    }
    ids <- intersect(c("boundary_id", "plot_id", "tree_id", x$settings$by,
                       "plant_category", "species_name", "dbh_class"), names(z))
    z <- z[, c(ids, setdiff(names(z), ids)), drop = FALSE]
    original <- names(z)
    mapped <- unname(labels[original])
    missing <- is.na(mapped)
    mapped[missing] <- tools::toTitleCase(gsub("_", " ", sub("^group_", "", original[missing])))
    names(z) <- make.unique(mapped)
    openxlsx::addWorksheet(wb, sheet, gridLines = TRUE)
    openxlsx::writeData(wb, sheet, z, headerStyle = header, keepNA = FALSE)
    if ("Species" %in% names(z)) {
      total_rows <- which(!is.na(z$Species) & z$Species == "Overall") + 1L
      if (length(total_rows)) {
        total_style <- openxlsx::createStyle(textDecoration = "bold")
        openxlsx::addStyle(wb, sheet, total_style, rows = total_rows,
                           cols = seq_len(ncol(z)), gridExpand = TRUE, stack = TRUE)
      }
    }
    openxlsx::freezePane(wb, sheet, firstRow = TRUE)
    openxlsx::setColWidths(wb, sheet, seq_len(ncol(z)), widths = "auto")
    openxlsx::setRowHeights(wb, sheet, 1, heights = 18)
    for (j in which(vapply(z, is.numeric, logical(1)))) {
      v <- z[[j]]
      st <- if (original[j] %in% c("count", "n_plots", "n_records", "n_sampled_plots", "n_present_plots", "n_stems_dbh", "n_stems_height", "abundance", "richness")) integer else decimal
      if (original[j] %in% c("valid_plots", "N")) st <- integer
      if (grepl("basal_area_m2|^ba_m2", original[j])) st <- fine
      openxlsx::addStyle(wb, sheet, st, rows = seq_len(nrow(z)) + 1L,
                         cols = j, gridExpand = TRUE, stack = TRUE)
      if (sheet == "06_Diversity" && original[j] == "Pooled") {
        rr <- which(z$Index == "Richness") + 1L
        if (length(rr)) openxlsx::addStyle(wb, sheet, integer, rows = rr, cols = j, stack = TRUE)
      }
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
    Section = c(
      "1. Scope and assumptions",
      "1. Scope and assumptions",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "2. Analytical methods",
      "3. Statistical summaries",
      "3. Statistical summaries",
      "3. Statistical summaries",
      "4. Interpretation and abbreviations",
      "4. Interpretation and abbreviations",
      "4. Interpretation and abbreviations",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references",
      "5. Scientific references"),
    Topic = c(
      "Scope",
      "Sampling support",
      "Composition",
      "Density",
      "Frequency",
      "Basal area",
      "Importance value",
      "Stand structure",
      "Diameter classes",
      "Regeneration",
      "Richness",
      "Shannon index",
      "Gini-Simpson index",
      "Pielou evenness",
      "Pooled diversity",
      "Mean and variability",
      "Valid observations",
      "Interpretation of SE",
      "Empty plots",
      "Missing values",
      "Abbreviations",
      "Avery & Burkhart (2002)",
      "Cochran (1977)",
      "Curtis & McIntosh (1950)",
      "Curtis & McIntosh (1951)",
      "Hurlbert (1971)",
      "Kent (2012)",
      "Magurran (2004)",
      "Pielou (1966)",
      "Shannon (1948)",
      "Simpson (1949)"),
    Method = c(
      "Descriptive analysis of observed forest inventory records, separately by selected group and vegetation category. Design-based inventory precision assessment is planned for Module 5.",
      "Area-standardized estimates use fixed sampled area within each vegetation category. Explicit zero-count records retain sampled empty plots.",
      "Relative abundance (RA, %) = 100 x species count / total count.",
      "Plot density (stems/ha) = 10000 x sum(count) / sampled area (m2). Relative density (RD, %) = 100 x species density / total density.",
      "Frequency (%) = 100 x occupied plots / sampled plots. Relative frequency (RF, %) = 100 x species frequency / sum of species frequencies.",
      "Individual BA (m2) = pi x DBH(cm)^2 / 40000. Plot BA (m2/ha) = 10000 x sum(count x individual BA) / sampled area (m2). Relative dominance (RDo, %) = 100 x species BA / total BA.",
      "IVI = RD + RF + RDo; maximum 300. Undefined if any component is unavailable. The fixed-plot implementation adapts the original random-pair approach using plot occupancy and basal area.",
      "Mean DBH and height = sum(count x measurement) / sum(count), using valid measurements. QMD = sqrt(sum(count x DBH^2) / sum(count)). Pooled stem estimates differ from unweighted means across valid plots.",
      "Lower-inclusive intervals; final interval includes its upper boundary. Class density and BA use the corresponding sampled area.",
      "Seedling and sapling densities use their respective sampled areas; vegetation categories are supplied by the user.",
      "S = number of observed taxa with positive counts.",
      "H = -sum(p x ln(p)), where p is the observed species proportion; natural logarithms.",
      "1 - sum(p^2), using observed species proportions. This is the with-replacement complement of concentration, not the finite-sample unbiased estimator.",
      "J = H / ln(S), defined only for S > 1.",
      "Indices calculated from summed observed counts within each group and category; not averages of plot indices.",
      "Arithmetic mean across valid plots; sample SD uses denominator n - 1. SE = SD / sqrt(n); CV (%) = 100 x SD / mean.",
      "n is the number of finite plot observations for the attribute. SD and SE require at least two valid observations; CV is undefined at zero mean.",
      "Conventional SE assumes independent plot observations. Design-based inventory precision is planned for Module 5.",
      "Empty plots have zero richness, Shannon and Gini-Simpson by convention. DBH, height and evenness are undefined.",
      "Blank cells represent unavailable or undefined values, not zero.",
      "BA: basal area; RA: relative abundance; RD: relative density; RF: relative frequency; RDo: relative dominance; IVI: importance value index; QMD: quadratic mean diameter; SD: standard deviation; SE: standard error; CV: coefficient of variation.",
      "Avery, T. E. and Burkhart, H. E. (2002). Forest Measurements. 5th ed. McGraw-Hill.",
      "Cochran, W. G. (1977). Sampling Techniques. 3rd ed. Wiley.",
      "Curtis, J. T. & McIntosh, R. P. (1950). The interrelations of certain analytic and synthetic phytosociological characters. Ecology 31:434-455.",
      "Curtis, J. T. & McIntosh, R. P. (1951). An upland forest continuum in the prairie-forest border region of Wisconsin. Ecology 32:476-496.",
      "Hurlbert, S. H. (1971). The nonconcept of species diversity: A critique and alternative parameters. Ecology 52:577-586.",
      "Kent, M. (2012). Vegetation Description and Data Analysis: A Practical Approach. 2nd ed. Wiley-Blackwell.",
      "Magurran, A. E. (2004). Measuring Biological Diversity. Blackwell Publishing.",
      "Pielou, E. C. (1966). The measurement of diversity in different types of biological collections. Journal of Theoretical Biology 13:131-144.",
      "Shannon, C. E. (1948). A mathematical theory of communication. Bell System Technical Journal 27:379-423.",
      "Simpson, E. H. (1949). Measurement of diversity. Nature 163:688."),
    Reference = c(
      "",
      "",
      "Kent (2012)",
      "Avery & Burkhart (2002); Kent (2012)",
      "Curtis & McIntosh (1950); Kent (2012)",
      "Avery & Burkhart (2002); Kent (2012)",
      "Curtis & McIntosh (1951); Kent (2012)",
      "Avery & Burkhart (2002)",
      "",
      "",
      "Magurran (2004)",
      "Shannon (1948)",
      "Simpson (1949); Hurlbert (1971), Eq. 4",
      "Pielou (1966); Magurran (2004)",
      "",
      "Cochran (1977)",
      "",
      "Cochran (1977)",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      "",
      ""))
  if (length(x$skipped)) methods <- rbind(methods, data.frame(
    Section = "6. Analysis limitations", Topic = names(x$skipped),
    Method = unname(x$skipped), Reference = ""))
  add("01_Description", methods)
  openxlsx::setColWidths(wb, "01_Description", 1:4, widths = c(30, 28, 90, 42))
  openxlsx::addStyle(wb, "01_Description", openxlsx::createStyle(wrapText = TRUE, valign = "top"),
    rows = seq_len(nrow(methods)) + 1L, cols = 1:4, gridExpand = TRUE, stack = TRUE)
  openxlsx::setRowHeights(wb, "01_Description", seq_len(nrow(methods)) + 1L,
    heights = pmax(32, 16 * (1 + pmax(ceiling(nchar(methods$Method)/75),
      ceiling(nchar(methods$Reference)/35), ceiling(nchar(methods$Section)/24)))))
  # Join only on explicit identifiers; never on shared measurements.
  join <- function(left, right, keys, fields = NULL) {
    if (!is.data.frame(right) || !nrow(right)) return(left)
    if (!is.null(fields)) right <- right[, intersect(c(keys, fields), names(right)), drop = FALSE]
    if (!is.data.frame(left) || !nrow(left)) return(right)
    if (!length(keys) && nrow(left) == 1L && nrow(right) == 1L)
      return(cbind(left, right[, setdiff(names(right), names(left)), drop = FALSE]))
    if (!length(keys) || !all(keys %in% names(left)) || !all(keys %in% names(right)))
      stop("Cannot consolidate tables: incompatible identifiers.", call. = FALSE)
    if (anyDuplicated(left[keys]) || anyDuplicated(right[keys]))
      stop("Cannot consolidate tables: duplicate identifiers.", call. = FALSE)
    right <- right[, c(keys, setdiff(names(right), names(left))), drop = FALSE]
    merge(left, right, by = keys, all = TRUE, sort = FALSE)
  }
  groups <- x$settings$by
  category <- if (any(vapply(list(a$density$result$total, a$composition$result,
                                  a$diversity$result, a$stand_structure$result),
                             function(z) "plant_category" %in% names(z), logical(1))))
    "plant_category" else character()
  keys <- c(groups, category)
  forest <- NULL
  forest_rows <- function(z, field, attribute, unit, basis, sd = NULL, se = NULL, cv = NULL, n = NULL) {
    if (!is.data.frame(z) || !field %in% names(z)) return(NULL)
    get <- function(nm) if (length(nm) && nm %in% names(z)) z[[nm]] else rep(NA_real_, nrow(z))
    out <- z[, intersect(keys, names(z)), drop = FALSE]
    out$Attribute <- attribute; out$Unit <- unit; out$Basis <- basis
    out$N <- get(n); out$Estimate <- get(field); out$SD <- get(sd)
    out$SE <- get(se); out$CV_pct <- get(cv)
    out[is.finite(out$Estimate), , drop = FALSE]
  }
  d <- a$density$result$total; b <- a$basal_area$result$total
  s <- a$stand_structure$result; v <- a$diversity$result
  rows <- list(
    forest_rows(d, "mean_density_ha", "Density", "stems/ha", "Plots", "sd_density_ha", "se_density_ha", "cv_pct", "n_plots"),
    forest_rows(b, "mean_basal_area_ha", "Basal area", "m\u00b2/ha", "Plots", "sd_basal_area_ha", "se_basal_area_ha", "cv_pct", "n_plots"),
    forest_rows(s, "mean_dbh_cm", "Mean DBH", "cm", "Pooled stems", n = "n_stems_dbh"),
    forest_rows(s, "qmd_cm", "QMD", "cm", "Pooled stems", n = "n_stems_dbh"),
    forest_rows(s, "mean_height_m", "Mean height", "m", "Pooled stems", n = "n_stems_height"))
  for (metric in c("richness", "shannon", "simpson", "pielou")) {
    rows[[length(rows) + 1L]] <- forest_rows(v, paste0("mean_", metric),
      tools::toTitleCase(metric), if (metric == "richness") "species/plot" else "index",
      "Plots", paste0("sd_", metric), paste0("se_", metric),
      paste0("cv_", metric), paste0("n_", metric))
  }
  for (metric in c("mean_dbh_cm", "qmd_cm", "mean_height_m")) {
    rows[[length(rows) + 1L]] <- forest_rows(a$stand_structure$plot_statistics,
      paste0("mean_", metric), switch(metric, mean_dbh_cm = "Mean DBH",
        qmd_cm = "QMD", mean_height_m = "Mean height"), if (metric == "mean_height_m") "m" else "cm",
      "Valid plots", paste0("sd_", metric), paste0("se_", metric),
      paste0("cv_", metric), paste0("n_", metric))
  }
  rows <- Filter(function(z) is.data.frame(z) && nrow(z), rows)
  if (length(rows)) {
    cols <- unique(unlist(lapply(rows, names)))
    rows <- lapply(rows, function(z) {
      for (nm in setdiff(cols, names(z))) z[[nm]] <- NA
      z[cols]
    })
    forest <- do.call(rbind, rows)
  }
  add(if (length(groups)) "02_Group_Summary" else "02_Forest_Summary", forest)
  sk <- c(keys, "species_name")
  species <- NULL
  species <- join(species, a$composition$result, sk, c("abundance", "relative_abundance_pct"))
  species <- join(species, a$density$result$by_taxon, sk, c("mean_density_ha", "relative_density_pct"))
  species <- join(species, a$frequency$result, sk, c("frequency_pct", "relative_frequency_pct"))
  species <- join(species, a$basal_area$result$by_taxon, sk, c("mean_basal_area_ha", "relative_dominance_pct"))
  species <- join(species, a$ivi$result, sk, "ivi")
  add("03_Species_Composition", species)
  add("04_Species_Density", combine(a$density$result))
  add("05_Species_Basal_Area", combine(a$basal_area$result))
  pooled <- a$diversity$pooled
  if (is.data.frame(pooled)) {
    for (metric in intersect(c("richness", "shannon", "simpson", "pielou"), names(pooled)))
      names(pooled)[names(pooled) == metric] <- paste0("pooled_", metric)
    v <- join(v, pooled, keys)
  }
  if (is.data.frame(v) && nrow(v)) {
    diversity_long <- do.call(rbind, lapply(c("richness", "shannon", "simpson", "pielou"), function(metric) {
      z <- v[, intersect(keys, names(v)), drop = FALSE]
      z$Index <- tools::toTitleCase(metric)
      get <- function(prefix) {
        nm <- paste0(prefix, "_", metric)
        if (nm %in% names(v)) v[[nm]] else rep(NA_real_, nrow(v))
      }
      z$valid_plots <- get("n")
      z$Mean <- get("mean")
      z$SD <- get("sd")
      z$SE <- get("se")
      z$CV_pct <- get("cv")
      z$Pooled <- get("pooled")
      z
    }))
    ordering <- lapply(intersect(groups, names(diversity_long)), function(k) diversity_long[[k]])
    if ("plant_category" %in% names(diversity_long)) {
      cat <- as.character(diversity_long$plant_category)
      rank <- match(tolower(cat), c("tree", "sapling", "seedling"))
      rank[is.na(rank)] <- 4L
      ordering <- c(ordering, list(rank, cat))
    }
    ordering <- c(ordering, list(match(diversity_long$Index, c("Richness", "Shannon", "Simpson", "Pielou"))))
    diversity_long <- diversity_long[do.call(order, ordering), , drop = FALSE]
    add("06_Diversity", diversity_long)
  }
  add("07_Diameter_Structure", a$stand_structure$dbh_class_analysis$total$summary)
  add("08_Species_Diameter", a$stand_structure$dbh_class_analysis$by_species$summary)
  add("09_Regeneration", combine(a$regeneration$result))
  pk <- c(".plot_key", keys)
  plots <- NULL
  plots <- join(plots, a$density$plot_data$total, pk)
  plots <- join(plots, a$basal_area$plot_data$total, pk)
  plots <- join(plots, a$diversity$plot_data, pk)
  plots <- join(plots, a$stand_structure$plot_summary, pk,
                c("plot_id", "boundary_id", "n_stems_dbh", "mean_dbh_cm", "qmd_cm",
                  "n_stems_height", "mean_height_m"))
  add("10_Plot_Level", plots)
  add("11_Tree_Level", a$basal_area$tree_data)
  openxlsx::saveWorkbook(wb, file, overwrite = overwrite)
  invisible(normalizePath(file, winslash = "/", mustWork = TRUE))
}
