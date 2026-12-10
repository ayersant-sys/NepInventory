# Base R regression tests; run automatically by R CMD check.
library(NepInventory)
d <- utils::read.csv("fixtures/Module1_raw_inventory.csv", stringsAsFactors = FALSE, na.strings = c("", "NA"))
check <- function(actual, expected, label) {
  if (!isTRUE(all.equal(as.numeric(actual), as.numeric(expected), tolerance = 1e-8)))
    stop("Module 1 benchmark mismatch: ", label, call. = FALSE)
}
stopifnot(nrow(d) == 929L, length(unique(d$plot_id)) == 30L)
check(sum(d$count[d$plant_category == "Tree"]), 701, "fixed tree count")
check(sum(d$count[d$plant_category == "Sapling"]), 774, "fixed sapling count")
check(sum(d$count[d$plant_category == "Seedling"]), 1684, "fixed seedling count")

verify <- function(d, a) {
  for (cat in unique(d$plant_category)) {
    z <- d[d$plant_category == cat, , drop = FALSE]
    plots <- unique(z$plot_id)
    n <- length(plots)
    taxa <- sort(unique(z$species_name[z$count > 0]))
    m <- matrix(0, n, length(taxa), dimnames = list(plots, taxa))
    g <- m
    for (i in which(z$count > 0)) {
      p <- z$plot_id[i]; s <- z$species_name[i]
      m[p,s] <- m[p,s] + z$count[i]
      if (!is.na(z$dbh_cm[i]))
        g[p,s] <- g[p,s] + pi * z$dbh_cm[i]^2 / 40000 * z$count[i]
    }
    area <- vapply(plots, function(p) unique(z$sample_plot_size_m2[z$plot_id == p]), numeric(1))
    den <- m * (10000 / area)
    ba <- g * (10000 / area)
    select <- function(t) t[t$plant_category == cat, , drop = FALSE]
    species <- function(t) {
      t <- select(t)
      t[match(taxa, t$species_name), , drop = FALSE]
    }
    total <- select(a$density$result$total)
    check(total$mean_density_ha, mean(rowSums(den)), paste(cat, "density"))
    check(total$sd_density_ha, sd(rowSums(den)), paste(cat, "density SD"))
    check(total$se_density_ha, sd(rowSums(den))/sqrt(n), paste(cat, "density SE"))
    check(total$cv_pct, 100*sd(rowSums(den))/mean(rowSums(den)), paste(cat, "density CV"))
    check(species(a$density$result$by_taxon)$mean_density_ha, colMeans(den), paste(cat, "species density"))
    comp <- species(a$composition$result)
    check(comp$abundance, colSums(m), paste(cat, "abundance"))
    check(comp$relative_abundance_pct, 100*colSums(m)/sum(m), paste(cat, "relative abundance"))
    freq <- colMeans(m > 0)*100
    f <- species(a$frequency$result)
    check(f$frequency_pct, freq, paste(cat, "frequency"))
    check(f$relative_frequency_pct, 100*freq/sum(freq), paste(cat, "relative frequency"))
    indices <- function(v) {
      p <- v[v > 0]/sum(v)
      s <- length(p); h <- -sum(p*log(p))
      c(richness=s, shannon=h, simpson=if(s) 1-sum(p^2) else 0,
        pielou=if(s > 1) h/log(s) else NA_real_)
    }
    v <- t(apply(m, 1, indices))
    dv <- select(a$diversity$result)
    pooled <- select(a$diversity$pooled)
    for (metric in colnames(v)) {
      y <- v[,metric]; y <- y[is.finite(y)]
      check(dv[[paste0("mean_",metric)]], mean(y), paste(cat, metric))
      check(dv[[paste0("sd_",metric)]], sd(y), paste(cat, metric, "SD"))
      check(pooled[[metric]], indices(colSums(m))[metric], paste(cat, "pooled", metric))
    }
    if (cat %in% c("Sapling","Seedling"))
      check(select(a$regeneration$result$total)$mean_density_ha, mean(rowSums(den)), paste(cat, "regeneration"))
    if (cat == "Tree") {
      check(select(a$basal_area$result$total)$mean_basal_area_ha, mean(rowSums(ba)), "tree BA")
      check(species(a$basal_area$result$by_taxon)$mean_basal_area_ha, colMeans(ba), "species BA")
      check(species(a$ivi$result)$ivi, 100*(colMeans(den)/sum(colMeans(den)) + freq/sum(freq) + colMeans(ba)/sum(colMeans(ba))), "IVI")
      st <- select(a$stand_structure$result)
      valid <- z$count > 0 & !is.na(z$dbh_cm)
      check(st$mean_dbh_cm, weighted.mean(z$dbh_cm[valid], z$count[valid]), "mean DBH")
      check(st$qmd_cm, sqrt(weighted.mean(z$dbh_cm[valid]^2,z$count[valid])), "QMD")
      valid <- z$count > 0 & !is.na(z$height_m)
      check(st$mean_height_m, weighted.mean(z$height_m[valid], z$count[valid]), "mean height")
      cl <- a$stand_structure$dbh_class_analysis$total$summary
      cl <- select(cl)
      check(sum(cl$mean_density_ha), mean(rowSums(den)), "diameter class density conservation")
      check(sum(cl$mean_basal_area_ha), mean(rowSums(ba)), "diameter class BA conservation")
    }
  }
}
r <- structure_analysis(d)
stopifnot(length(r$skipped) == 0L)
verify(d, r$analyses)
# Grouped output must equal independent calculations within each group.
rg <- structure_analysis(d, by = "group_forest_type")
stopifnot(length(rg$skipped) == 0L)
for (group in unique(d$group_forest_type)) {
  subset_group <- function(x) {
    if (is.data.frame(x)) {
      if ("group_forest_type" %in% names(x))
        x <- x[x$group_forest_type == group, , drop = FALSE]
      return(x)
    }
    if (is.list(x)) return(lapply(x, subset_group))
    x
  }
  verify(d[d$group_forest_type == group, , drop = FALSE], subset_group(rg$analyses))
}
