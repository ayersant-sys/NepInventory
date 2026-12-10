#' Forest frequency analysis
#'
#' Calculates absolute frequency (percentage of sampled plots in which a taxon
#' occurs) and relative frequency for a selected taxonomic level.
#'
#' @inheritParams forest_density
#' @return An object of class `forest_frequency_result`.
#' @export
forest_frequency <- function(data, by = NULL, taxon = "species_name", plant_category = NULL) {
  x <- .prepare_longform_inventory(data)
  d <- .m1_filter_category(x$records, plant_category)
  by <- .m1_validate_by(d, by)
  .m1_require(d, c(taxon, "count"), "Forest frequency")
  d <- .m1_add_plot_key(d)
  category_col <- .m1_add_category(d)
  if (!is.null(category_col)) d$.plant_category <- ifelse(is.na(d$plant_category), "Unclassified", d$plant_category)

  named <- !is.na(d[[taxon]]) & !is.na(d$count) & d$count > 0
  taxa <- sort(unique(as.character(d[[taxon]][named])))
  if (!length(taxa)) stop("Forest frequency cannot be calculated because no positive-count taxon records were found.", call. = FALSE)

  sample_keys <- c(".plot_key", by, category_col)
  sampled <- unique(d[sample_keys])
  presence <- unique(d[named, c(sample_keys, taxon), drop = FALSE])

  frames <- lapply(taxa, function(tt) {
    z <- sampled
    z[[taxon]] <- tt
    z
  })
  frame <- do.call(rbind, frames)
  pkey <- do.call(paste, c(presence[c(sample_keys, taxon)], sep = "\r"))
  fkey <- do.call(paste, c(frame[c(sample_keys, taxon)], sep = "\r"))
  frame$present <- as.integer(fkey %in% pkey)

  keys <- c(by, category_col, taxon)
  one <- function(z) {
    n <- length(unique(z$.plot_key))
    np <- sum(z$present)
    data.frame(n_sampled_plots = n, n_present_plots = np,
               frequency_pct = if (n > 0) np / n * 100 else NA_real_)
  }
  out <- .m1_split_apply(frame, keys, one)

  rel_keys <- c(by, category_col)
  if (!length(rel_keys)) {
    den <- sum(out$frequency_pct, na.rm = TRUE)
    out$relative_frequency_pct <- if (den > 0) out$frequency_pct / den * 100 else NA_real_
  } else {
    rk <- interaction(out[rel_keys], drop = TRUE, lex.order = TRUE, sep = "\r")
    out$relative_frequency_pct <- ave(out$frequency_pct, rk,
      FUN = function(v) if (sum(v, na.rm = TRUE) > 0) v / sum(v, na.rm = TRUE) * 100 else NA_real_)
  }
  out <- .m1_restore_names(out)
  frame <- .m1_restore_names(frame)

  ans <- list(
    result = out,
    plot_data = frame,
    figure_data = out,
    interpretation = "Frequency is the percentage of sampled plots in which each taxon occurred. Relative frequency expresses each taxon's frequency as a percentage of the summed frequencies of all taxa.",
    settings = list(by = by, taxon = taxon, plant_category = plant_category)
  )
  class(ans) <- "forest_frequency_result"
  ans
}

#' Forest basal area and dominance analysis
#'
#' Calculates basal area from DBH and summarizes basal area per hectare overall
#' and by taxon. Relative dominance is based on taxon basal area per hectare.
#'
#' @inheritParams forest_density
#' @return An object of class `forest_basal_area_result`.
#' @export
forest_basal_area <- function(data, by = NULL, taxon = "species_name", plant_category = NULL) {
  x <- .prepare_longform_inventory(data)
  d <- .m1_filter_category(x$records, plant_category)
  by <- .m1_validate_by(d, by)
  .m1_require(d, c("dbh_cm", "sample_plot_size_m2", "count"), "Basal area")
  d <- .m1_add_plot_key(d)
  category_col <- .m1_add_category(d)
  if (!is.null(category_col)) d$.plant_category <- ifelse(is.na(d$plant_category), "Unclassified", d$plant_category)

  # Check missing DBH within vegetation layers selected for basal area.
  measured_layer <- rep(TRUE, nrow(d))
  if (!is.null(category_col) && is.null(plant_category)) {
    measured_categories <- unique(d[[category_col]][!is.na(d$dbh_cm) & d$count > 0])
    measured_layer <- d[[category_col]] %in% measured_categories
  }
  missing_dbh <- measured_layer & !is.na(d$count) & d$count > 0 & is.na(d$dbh_cm)
  if (any(missing_dbh)) {
    stop(sprintf("Missing DBH in %d positive-count record(s). Affected plots: %s. Complete the measurements before calculating basal area.",
                 sum(missing_dbh), paste(unique(d$.plot_key[missing_dbh]), collapse = ", ")),
         call. = FALSE)
  }

  # Require explicit sampling support for every relevant record.
  support_key <- if (is.null(category_col)) d$.plot_key else
    interaction(d$.plot_key, d[[category_col]], drop = TRUE)
  relevant <- measured_layer & !is.na(d$count)
  if (all(!is.na(d$count) & d$count == 0)) relevant <- rep(TRUE, nrow(d))
  missing_area <- relevant & is.na(d$sample_plot_size_m2)
  if (any(missing_area))
    stop(sprintf("Missing sample plot area in %d record(s). Affected plots: %s. Supply sample_plot_size_m2 for every relevant record.",
                 sum(missing_area), paste(unique(d$.plot_key[missing_area]), collapse = ", ")), call. = FALSE)
  for (idx in split(seq_len(nrow(d)), support_key)) {
    if (!any(relevant[idx])) next
    areas <- unique(d$sample_plot_size_m2[idx][!is.na(d$sample_plot_size_m2[idx])])
    if (length(areas) > 1L)
      stop(sprintf("Inconsistent sample plot areas in plot %s within the same vegetation category.", d$.plot_key[idx[1L]]), call. = FALSE)
  }

  # Fixed sampling area across plots within each selected vegetation category.
  layer_key <- if (is.null(category_col)) rep("All records", nrow(d)) else d[[category_col]]
  for (idx in split(which(relevant), layer_key[relevant])) {
    areas <- unique(d$sample_plot_size_m2[idx])
    if (length(areas) > 1L)
      stop(sprintf("Sample plot area must be constant across plots within vegetation category '%s'.", layer_key[idx[1L]]), call. = FALSE)
  }

  usable <- !is.na(d$dbh_cm) & !is.na(d$sample_plot_size_m2) & !is.na(d$count) & d$count > 0
  empty <- !is.na(d$count) & d$count == 0 & !is.na(d$sample_plot_size_m2)
  if (!any(usable) && !(all(!is.na(d$count) & d$count == 0) && all(empty))) stop("Basal area cannot be calculated because no usable DBH/count/area records were found.", call. = FALSE)
  # Retain explicitly empty sampled plots in the measured vegetation layers.
  if (!is.null(category_col) && any(usable)) {
    empty <- empty & d[[category_col]] %in% d[[category_col]][usable]
  }
  plot_base <- .m1_support_table(d[usable | empty, , drop = FALSE], by, category_col)
  d <- d[usable, , drop = FALSE]

  d$basal_area_m2 <- pi * d$dbh_cm^2 / 40000 * d$count
  tree_cols <- unique(c("boundary_id", "plot_id", "tree_id", by,
                        "plant_category", "family", "genus", "species_name",
                        taxon, "count", "sample_plot_size_m2", "dbh_cm", "height_m"))
  tree_data <- d[intersect(tree_cols, names(d))]
  tree_data$basal_area_m2_tree <- pi * d$dbh_cm^2 / 40000
  tree_data$basal_area_m2_record <- d$basal_area_m2
  rownames(tree_data) <- NULL
  total_keys <- c(".plot_key", by, category_col)
  if (nrow(d)) {
    ba <- stats::aggregate(d$basal_area_m2, d[total_keys], sum, na.rm = TRUE)
    names(ba)[ncol(ba)] <- "basal_area_m2"
  } else {
    ba <- plot_base[total_keys]
    ba$basal_area_m2 <- 0
  }
  total_plot <- merge(plot_base, ba, by = total_keys, all.x = TRUE, sort = FALSE)
  total_plot$basal_area_m2[is.na(total_plot$basal_area_m2)] <- 0
  total_plot$basal_area_ha <- total_plot$basal_area_m2 / total_plot$sample_plot_size_m2 * 10000
  total_summary <- .m1_summary_numeric(total_plot, "basal_area_ha", c(by, category_col), "basal_area_ha")

  taxon_summary <- taxon_plot <- NULL
  if (taxon %in% names(d)) {
    named <- !is.na(d[[taxon]])
    if (any(named)) {
      taxa <- sort(unique(as.character(d[[taxon]][named])))
      frames <- lapply(taxa, function(tt) { z <- plot_base; z[[taxon]] <- tt; z })
      frame <- do.call(rbind, frames)
      dn <- d[named, , drop = FALSE]
      keys <- c(".plot_key", by, category_col, taxon)
      z <- stats::aggregate(dn$basal_area_m2, dn[keys], sum, na.rm = TRUE)
      names(z)[ncol(z)] <- "basal_area_m2"
      taxon_plot <- merge(frame, z, by = keys, all.x = TRUE, sort = FALSE)
      taxon_plot$basal_area_m2[is.na(taxon_plot$basal_area_m2)] <- 0
      taxon_plot$basal_area_ha <- taxon_plot$basal_area_m2 / taxon_plot$sample_plot_size_m2 * 10000
      taxon_summary <- .m1_summary_numeric(taxon_plot, "basal_area_ha", c(by, category_col, taxon), "basal_area_ha")

      rel_keys <- c(by, category_col)
      if (!length(rel_keys)) {
        den <- sum(taxon_summary$mean_basal_area_ha, na.rm = TRUE)
        taxon_summary$relative_dominance_pct <- if (den > 0) taxon_summary$mean_basal_area_ha / den * 100 else NA_real_
      } else {
        rk <- interaction(taxon_summary[rel_keys], drop = TRUE, lex.order = TRUE, sep = "\r")
        taxon_summary$relative_dominance_pct <- ave(taxon_summary$mean_basal_area_ha, rk,
          FUN = function(v) if (sum(v, na.rm = TRUE) > 0) v / sum(v, na.rm = TRUE) * 100 else NA_real_)
      }
    }
  }

  total_summary <- .m1_restore_names(total_summary)
  taxon_summary <- .m1_restore_names(taxon_summary)
  total_plot <- .m1_restore_names(total_plot)
  taxon_plot <- .m1_restore_names(taxon_plot)

  ans <- list(
    result = list(total = total_summary, by_taxon = taxon_summary),
    plot_data = list(total = total_plot, by_taxon = taxon_plot),
    tree_data = tree_data,
    figure_data = taxon_summary,
    interpretation = "Basal area was calculated from DBH and standardized to square metres per hectare using the sampled support area. Relative dominance is each taxon's share of total mean basal area.",
    settings = list(by = by, taxon = taxon, plant_category = plant_category)
  )
  class(ans) <- "forest_basal_area_result"
  ans
}

#' Forest importance value index analysis
#'
#' Combines relative density, relative frequency, and relative dominance into
#' the conventional tree-layer importance value index (IVI; maximum 300).
#'
#' @inheritParams forest_density
#' @return An object of class `forest_ivi_result`.
#' @export
forest_ivi <- function(data, by = NULL, taxon = "species_name", plant_category = NULL) {
  den <- forest_density(data, by = by, taxon = taxon, plant_category = plant_category)$result$by_taxon
  fre <- forest_frequency(data, by = by, taxon = taxon, plant_category = plant_category)$result
  dom <- forest_basal_area(data, by = by, taxon = taxon, plant_category = plant_category)$result$by_taxon
  if (is.null(den) || is.null(dom)) stop("IVI requires taxon, count, sampled area, and DBH information.", call. = FALSE)

  common <- intersect(c(by, "plant_category", taxon), Reduce(intersect, list(names(den), names(fre), names(dom))))
  keep_den <- c(common, "relative_density_pct")
  keep_fre <- c(common, "relative_frequency_pct")
  keep_dom <- c(common, "relative_dominance_pct")
  out <- merge(den[keep_den], fre[keep_fre], by = common, all = TRUE, sort = FALSE)
  out <- merge(out, dom[keep_dom], by = common, all = TRUE, sort = FALSE)
  out$ivi <- out$relative_density_pct + out$relative_frequency_pct + out$relative_dominance_pct
  out <- out[order(out$ivi, decreasing = TRUE, na.last = TRUE), , drop = FALSE]
  rownames(out) <- NULL

  ans <- list(
    result = out,
    plot_data = NULL,
    figure_data = out,
    interpretation = "IVI combines relative density, relative frequency, and relative dominance. Higher values indicate greater structural and compositional importance within the analyzed vegetation layer.",
    settings = list(by = by, taxon = taxon, plant_category = plant_category)
  )
  class(ans) <- "forest_ivi_result"
  ans
}

#' Forest diversity analysis
#'
#' Calculates plot-level taxon richness, Shannon diversity, Simpson diversity
#' (1 - sum p^2), and Pielou evenness, with optional grouped summaries.
#'
#' @inheritParams forest_density
#' @return An object of class `forest_diversity_result`.
#' @export
forest_diversity <- function(data, by = NULL, taxon = "species_name", plant_category = NULL) {
  x <- .prepare_longform_inventory(data)
  d <- .m1_filter_category(x$records, plant_category)
  by <- .m1_validate_by(d, by)
  .m1_require(d, c(taxon, "count"), "Forest diversity")
  d <- .m1_add_plot_key(d)
  category_col <- .m1_add_category(d)
  if (!is.null(category_col)) d$.plant_category <- ifelse(is.na(d$plant_category), "Unclassified", d$plant_category)

  plot_keys <- c(".plot_key", "plot_id", intersect("boundary_id", names(d)), by, category_col)
  sample_units <- unique(d[plot_keys])
  calc_one <- function(z) {
    z <- z[!is.na(z[[taxon]]) & !is.na(z$count) & z$count > 0, , drop = FALSE]
    if (!nrow(z)) return(data.frame(richness = 0, shannon = 0, simpson = 0, pielou = NA_real_))
    counts <- tapply(z$count, z[[taxon]], sum, na.rm = TRUE)
    counts <- counts[counts > 0]
    S <- length(counts)
    p <- counts / sum(counts)
    H <- -sum(p * log(p))
    sim <- 1 - sum(p^2)
    J <- if (S > 1) H / log(S) else NA_real_
    data.frame(richness = S, shannon = H, simpson = sim, pielou = J)
  }

  pk <- interaction(d[c(".plot_key", category_col)], drop = TRUE, lex.order = TRUE, sep = "\r")
  chunks <- split(d, pk, drop = TRUE)
  rows <- lapply(chunks, function(z) cbind(z[1, plot_keys, drop = FALSE], calc_one(z)))
  plot_data <- do.call(rbind, rows)
  rownames(plot_data) <- NULL

  summary_keys <- c(by, category_col)
  one_summary <- function(z) {
    out <- data.frame(n_plots = nrow(z))
    for (metric in c("richness", "shannon", "simpson", "pielou")) {
      out <- cbind(out, .m1_valid_stats(z[[metric]], metric))
    }
    out
  }
  pooled <- .m1_restore_names(.m1_split_apply(d, summary_keys, calc_one))
  result <- .m1_split_apply(plot_data, summary_keys, one_summary)
  result <- .m1_restore_names(result)
  plot_data <- .m1_restore_names(plot_data)

  ans <- list(
    result = result,
    pooled = pooled,
    plot_data = plot_data,
    figure_data = plot_data,
    interpretation = "Diversity was calculated at the sampled-plot level. Shannon uses natural logarithms, Simpson is reported as 1 - sum(p^2), and Pielou evenness is Shannon divided by log(richness).",
    settings = list(by = by, taxon = taxon, plant_category = plant_category)
  )
  class(ans) <- "forest_diversity_result"
  ans
}

#' Forest stand-structure analysis
#'
#' Summarizes DBH and height, calculates quadratic mean diameter (QMD), and
#' creates a DBH-class table when DBH is available.
#'
#' @param data A long-form NepInventory dataset or file path.
#' @param by Optional grouping columns.
#' @param plant_category Optional plant-category filter.
#' @param dbh_breaks Optional numeric DBH class boundaries. When omitted,
#'   classes are generated from zero using dbh_width.
#' @param dbh_width Positive class width in cm (default 10), used when dbh_breaks is omitted.
#' @return An object of class `forest_structure_result`.
#' @export
forest_structure <- function(data, by = NULL, plant_category = NULL, dbh_breaks = NULL, dbh_width = 10) {
  x <- .prepare_longform_inventory(data)
  d <- .m1_filter_category(x$records, plant_category)
  by <- .m1_validate_by(d, by)
  d <- .m1_add_plot_key(d)
  category_col <- .m1_add_category(d)
  if (!is.null(category_col)) d$.plant_category <- ifelse(is.na(d$plant_category), "Unclassified", d$plant_category)
  keys <- c(by, category_col)

  all_empty <- all(!is.na(d$count) & d$count == 0)
  has_dbh <- "dbh_cm" %in% names(d) && (any(!is.na(d$dbh_cm)) || (all_empty && !is.null(dbh_breaks)))
  has_height <- "height_m" %in% names(d) && any(!is.na(d$height_m))
  if (!has_dbh && !has_height) stop("Forest structure requires `dbh_cm` and/or `height_m`.", call. = FALSE)
  if (!"count" %in% names(d)) d$count <- 1

  calc <- function(z) {
    out <- data.frame(n_records = nrow(z))
    if (has_dbh) {
      q <- z[!is.na(z$dbh_cm) & !is.na(z$count) & z$count > 0, , drop = FALSE]
      if (nrow(q)) {
        out$n_stems_dbh <- sum(q$count)
        out$mean_dbh_cm <- weighted.mean(q$dbh_cm, q$count)
        out$median_dbh_cm <- stats::median(rep(q$dbh_cm, pmax(1L, as.integer(round(q$count)))))
        out$qmd_cm <- sqrt(sum(q$count * q$dbh_cm^2) / sum(q$count))
      } else {
        out$n_stems_dbh <- 0; out$mean_dbh_cm <- NA_real_; out$median_dbh_cm <- NA_real_; out$qmd_cm <- NA_real_
      }
    }
    if (has_height) {
      q <- z[!is.na(z$height_m) & !is.na(z$count) & z$count > 0, , drop = FALSE]
      if (nrow(q)) {
        out$n_stems_height <- sum(q$count)
        out$mean_height_m <- weighted.mean(q$height_m, q$count)
        out$min_height_m <- min(q$height_m)
        out$max_height_m <- max(q$height_m)
      } else {
        out$n_stems_height <- 0; out$mean_height_m <- NA_real_; out$min_height_m <- NA_real_; out$max_height_m <- NA_real_
      }
    }
    out
  }
  result <- .m1_split_apply(d, keys, calc)
  result <- .m1_restore_names(result)

  plot_keys <- unique(c(".plot_key", "plot_id", intersect("boundary_id", names(d)), keys))
  plot_summary <- .m1_split_apply(d, plot_keys, calc)
  plot_statistics <- .m1_split_apply(plot_summary, keys, function(z) {
    out <- data.frame(n_plots = nrow(z))
    for (metric in intersect(c("mean_dbh_cm", "qmd_cm", "mean_height_m"), names(z))) {
      out <- cbind(out, .m1_valid_stats(z[[metric]], metric))
    }
    out
  })
  plot_summary <- .m1_restore_names(plot_summary)
  plot_statistics <- .m1_restore_names(plot_statistics)

  dbh_classes <- NULL
  dbh_class_analysis <- NULL
  if (has_dbh) {
    q <- d[!is.na(d$dbh_cm) & !is.na(d$count) & d$count > 0, , drop = FALSE]
    if (nrow(q) || all_empty) {
      if (is.null(dbh_breaks)) {
        if (!is.numeric(dbh_width) || length(dbh_width) != 1L ||
            !is.finite(dbh_width) || dbh_width <= 0)
          stop("dbh_width must be a positive finite number.", call. = FALSE)
        dbh_breaks <- seq(0, (floor(max(q$dbh_cm) / dbh_width) + 1) * dbh_width, by = dbh_width)
      }
      if (!is.numeric(dbh_breaks) || length(dbh_breaks) < 2L ||
          anyNA(dbh_breaks) || any(diff(dbh_breaks) <= 0))
        stop("dbh_breaks must be strictly increasing numeric boundaries.", call. = FALSE)
      q$dbh_class <- cut(q$dbh_cm, breaks = dbh_breaks, right = FALSE, include.lowest = TRUE)
      if (anyNA(q$dbh_class)) stop("DBH breaks must cover all measured diameters.", call. = FALSE)
      if (nrow(q)) {
        dbh_classes <- stats::aggregate(q$count, q[c(keys, "dbh_class")], sum)
        names(dbh_classes)[ncol(dbh_classes)] <- "stem_count"
        dbh_classes <- .m1_restore_names(dbh_classes)
      }
      if ("sample_plot_size_m2" %in% names(d)) {
        ba <- forest_basal_area(data, by = by, plant_category = plant_category)
        support <- ba$plot_data$total
        trees <- ba$tree_data
        if (nrow(trees)) trees <- .m1_add_plot_key(trees)
        if (nrow(trees) && "plant_category" %in% names(support))
          trees$plant_category <- ifelse(is.na(trees$plant_category), "Unclassified", trees$plant_category)
        gkeys <- c(by, intersect("plant_category", names(support)))
        if (length(gkeys) && anyNA(support[gkeys]))
          stop("Grouping values must be complete for DBH class analysis.", call. = FALSE)
        trees$dbh_class <- cut(trees$dbh_cm, dbh_breaks, right = FALSE, include.lowest = TRUE)
        lev <- levels(trees$dbh_class)
        make_table <- function(species = FALSE) {
          base <- support[unique(c(".plot_key", "plot_id", intersect("boundary_id", names(support)), gkeys, "sample_plot_size_m2"))]
          frame <- do.call(rbind, lapply(lev, function(cl) {
            z <- base; z$dbh_class <- cl; z
          }))
          if (species) frame <- do.call(rbind, lapply(sort(unique(trees$species_name)), function(sp) {
            z <- frame; z$species_name <- sp; z
          }))
          k <- c(".plot_key", gkeys, "dbh_class", if (species) "species_name")
          if (nrow(trees)) {
            obs <- stats::aggregate(trees[c("count", "basal_area_m2_record")], trees[k], sum)
            z <- merge(frame, obs, by = k, all.x = TRUE, sort = FALSE)
          } else {
            z <- frame
            z$count <- 0
            z$basal_area_m2_record <- 0
          }
          z$count[is.na(z$count)] <- 0
          z$basal_area_m2_record[is.na(z$basal_area_m2_record)] <- 0
          z$density_ha <- z$count * 10000 / z$sample_plot_size_m2
          z$basal_area_ha <- z$basal_area_m2_record * 10000 / z$sample_plot_size_m2
          sk <- setdiff(k, ".plot_key")
          den <- .m1_summary_numeric(z, "density_ha", sk, "density_ha")
          bas <- .m1_summary_numeric(z, "basal_area_ha", sk, "basal_area_ha")
          names(den)[names(den) == "cv_pct"] <- "density_cv_pct"
          names(bas)[names(bas) == "cv_pct"] <- "basal_area_cv_pct"
          sm <- merge(den, bas, by = c(sk, "n_plots"), sort = FALSE)
          relative <- function(v) if (sum(v) > 0) 100 * v / sum(v) else rep(NA_real_, length(v))
          for (v in c("density", "basal_area")) {
            vals <- sm[[paste0("mean_", v, "_ha")]]
            sm[[paste0("relative_", v, "_pct")]] <- if (length(gkeys))
              ave(vals, interaction(sm[gkeys], drop = TRUE), FUN = relative) else relative(vals)
          }
          sm$dbh_class <- factor(sm$dbh_class, levels = lev, ordered = TRUE)
          sm <- sm[do.call(order, sm[c(gkeys, "dbh_class", if (species) "species_name")]), , drop = FALSE]
          list(summary = sm, plot_data = z)
        }
        dbh_class_analysis <- list(total = make_table(), by_species = if (nrow(trees)) make_table(TRUE) else NULL)
      }
    }
  }

  ans <- list(
    result = result,
    plot_data = d,
    plot_summary = plot_summary,
    plot_statistics = plot_statistics,
    figure_data = dbh_classes,
    dbh_classes = dbh_classes,
    dbh_class_analysis = dbh_class_analysis,
    interpretation = "Stand structure summarizes available DBH and height measurements. QMD is the count-weighted quadratic mean diameter; DBH classes use observed stems represented by each record.",
    settings = list(by = by, plant_category = plant_category, dbh_breaks = dbh_breaks, dbh_width = dbh_width)
  )
  class(ans) <- "forest_structure_result"
  ans
}

#' Forest regeneration analysis
#'
#' Summarizes regeneration density by plant category and taxon. Categories are
#' taken exactly as recorded; guideline-based regeneration status belongs to the
#' Nepal Operational Plan module rather than this general ecological function.
#'
#' @inheritParams forest_density
#' @return An object of class `forest_regeneration_result`.
#' @export
forest_regeneration <- function(data, by = NULL, taxon = "species_name", plant_category = NULL) {
  x <- .prepare_longform_inventory(data)
  d <- x$records
  by <- .m1_validate_by(d, by)
  .m1_require(d, c("plant_category", "count", "sample_plot_size_m2", taxon), "Regeneration")
  cats <- unique(d$plant_category[!is.na(d$plant_category)])
  if (!length(cats)) stop("Regeneration analysis requires non-missing `plant_category` values.", call. = FALSE)
  if (is.null(plant_category)) plant_category <- cats

  den <- forest_density(d, by = by, taxon = taxon, plant_category = plant_category)
  ans <- list(
    result = den$result,
    plot_data = den$plot_data,
    figure_data = den$figure_data,
    interpretation = "Regeneration is summarized using the plant categories supplied by the user and standardized to stems per hectare with category-specific sampled support areas. No Nepal guideline status class is imposed in this general ecological module.",
    settings = list(by = by, taxon = taxon, plant_category = plant_category)
  )
  class(ans) <- "forest_regeneration_result"
  ans
}

#' Run Module 1: forest structure, composition and diversity
#'
#' Runs every Module 1 analysis supported by the columns supplied in the
#' one-sheet NepInventory input. Unsupported analyses are skipped with a reason
#' rather than causing the whole module to fail.
#'
#' @param data A long-form NepInventory dataset or file path.
#' @param by Optional grouping columns.
#' @param plant_category Optional plant-category filter.
#' @return An object of class `forest_structure_analysis`.
#' @export
structure_analysis <- function(data, by = NULL, plant_category = NULL) {
  x <- .prepare_longform_inventory(data)
  by <- .m1_validate_by(x$records, by)
  a <- x$availability$analyses
  out <- list()
  skipped <- character(0)

  if (isTRUE(a$density)) out$density <- forest_density(data, by = by, plant_category = plant_category) else skipped["density"] <- "Requires species_name, count and sample_plot_size_m2."
  if (isTRUE(a$frequency)) out$frequency <- forest_frequency(data, by = by, plant_category = plant_category) else skipped["frequency"] <- "Requires species_name."
  if (isTRUE(a$basal_area)) out$basal_area <- forest_basal_area(data, by = by, plant_category = plant_category) else skipped["basal_area"] <- "Requires dbh_cm and sample_plot_size_m2."
  if (isTRUE(a$ivi)) out$ivi <- forest_ivi(data, by = by, plant_category = plant_category) else skipped["ivi"] <- "Requires species_name, count, sample_plot_size_m2 and dbh_cm."
  if (isTRUE(a$diversity)) out$diversity <- forest_diversity(data, by = by, plant_category = plant_category) else skipped["diversity"] <- "Requires species_name and count."
  if (isTRUE(a$stand_structure)) out$stand_structure <- forest_structure(data, by = by, plant_category = plant_category) else skipped["stand_structure"] <- "Requires dbh_cm and/or height_m."
  if (isTRUE(a$regeneration)) out$regeneration <- forest_regeneration(data, by = by, plant_category = plant_category) else skipped["regeneration"] <- "Requires plant_category, species_name, count and sample_plot_size_m2."

  ans <- list(
    analyses = out,
    skipped = skipped,
    availability = x$availability,
    interpretation = sprintf("Module 1 completed %d supported analysis component%s; unsupported components were skipped without failing the workflow.", length(out), if (length(out) == 1L) "" else "s"),
    settings = list(by = by, plant_category = plant_category)
  )
  class(ans) <- "forest_structure_analysis"
  ans
}

# Print methods -------------------------------------------------------------

#' @export
print.forest_frequency_result <- function(x, ...) { cat("NepInventory forest frequency\n-----------------------------\n"); print(x$result, row.names = FALSE); cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_basal_area_result <- function(x, ...) { cat("NepInventory basal area and dominance\n-------------------------------------\n"); print(x$result$total, row.names = FALSE); if (!is.null(x$result$by_taxon)) { cat("\nTaxon-specific basal area:\n"); print(x$result$by_taxon, row.names = FALSE) }; cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_ivi_result <- function(x, ...) { cat("NepInventory importance value index\n-----------------------------------\n"); print(x$result, row.names = FALSE); cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_diversity_result <- function(x, ...) { cat("NepInventory forest diversity\n-----------------------------\n"); print(x$result, row.names = FALSE); cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_structure_result <- function(x, ...) { cat("NepInventory stand structure\n----------------------------\n"); print(x$result, row.names = FALSE); if (!is.null(x$dbh_classes)) { cat("\nDBH classes:\n"); print(x$dbh_classes, row.names = FALSE) }; cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_regeneration_result <- function(x, ...) { cat("NepInventory regeneration\n-------------------------\n"); print(x$result$total, row.names = FALSE); if (!is.null(x$result$by_taxon)) { cat("\nTaxon-specific regeneration density:\n"); print(x$result$by_taxon, row.names = FALSE) }; cat("\n", x$interpretation, "\n", sep = ""); invisible(x) }
#' @export
print.forest_structure_analysis <- function(x, ...) {
  cat("NepInventory Module 1: Forest Structure, Composition & Diversity\n")
  cat("----------------------------------------------------------------\n")
  cat("Completed:", if (length(x$analyses)) paste(names(x$analyses), collapse = ", ") else "none", "\n")
  if (length(x$skipped)) {
    cat("Skipped:\n")
    for (nm in names(x$skipped)) cat(" - ", nm, ": ", x$skipped[[nm]], "\n", sep = "")
  }
  invisible(x)
}

# Descriptive statistics over finite plot-level observations.
.m1_valid_stats <- function(v, metric) {
  v <- v[is.finite(v)]
  n <- length(v)
  m <- if (n) mean(v) else NA_real_
  s <- if (n > 1L) stats::sd(v) else NA_real_
  out <- data.frame(n, m, s, if (n > 1L) s / sqrt(n) else NA_real_,
                    if (n > 1L && m != 0) 100 * s / abs(m) else NA_real_)
  names(out) <- paste0(c("n_", "mean_", "sd_", "se_", "cv_"), metric)
  out
}
