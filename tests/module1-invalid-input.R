library(NepInventory)

d <- data.frame(plot_id = c("P1","P2","P3"),
  species_name = c("A","B",NA), plant_category = "Tree",
  count = c(1,2,0), sample_plot_size_m2 = 500,
  dbh_cm = c(20,30,NA), group_type = "Forest",
  stringsAsFactors = FALSE)

expect_error <- function(expr, message) {
  e <- tryCatch({force(expr); NULL}, error = identity)
  if (!inherits(e, "error") || !grepl(message, conditionMessage(e), fixed = TRUE))
    stop("Expected error containing: ", message, call. = FALSE)
}
change <- function(field, value, row = 1L) {
  z <- d
  z[[field]][row] <- value
  z
}
expect_error(structure_analysis(d[setdiff(names(d),"plot_id")]), "plot_id")
expect_error(structure_analysis(change("plot_id", "")), "plot_id")
expect_error(structure_analysis(change("species_name", NA)), "Missing species_name")
for (v in c(-1, 1.5, NA_real_))
  expect_error(structure_analysis(change("count", v)), "non-negative integers")
expect_error(structure_analysis(change("count", "abc")), "invalid numeric values")
expect_error(structure_analysis(change("dbh_cm", "abc")), "invalid numeric values")
expect_error(structure_analysis(change("dbh_cm", -1)), "must be positive")
expect_error(structure_analysis(change("sample_plot_size_m2", 0)), "must be positive")
expect_error(forest_density(change("sample_plot_size_m2", NA, 3L)), "requires sampled area")
expect_error(forest_density(change("sample_plot_size_m2", 400)), "constant across plots")
expect_error(forest_basal_area(change("dbh_cm", NA)), "Missing DBH")
expect_error(structure_analysis(change("group_type", NA), by="group_type"), "missing or blank")
expect_error(structure_analysis(change("group_type", ""), by="group_type"), "missing or blank")
expect_error(structure_analysis(d, by="group_absent"), "not found")
z <- rbind(d, d[1,])
z$tree_id <- c("T1","T2",NA,"T1")
expect_error(structure_analysis(z), "tree_id")
z <- rbind(d, d[1,])
z$group_type[4] <- "Other"
expect_error(structure_analysis(z), "constant within each plot")

# Optional missing measurements must not block unrelated components.
z <- d[setdiff(names(d),c("dbh_cm","sample_plot_size_m2"))]
r <- structure_analysis(z)
stopifnot(all(c("composition","frequency","diversity") %in% names(r$analyses)),
          all(c("density","basal_area","ivi") %in% names(r$skipped)))
r <- structure_analysis(change("sample_plot_size_m2", NA, 3L))
stopifnot("density" %in% names(r$skipped), "diversity" %in% names(r$analyses))
r <- structure_analysis(d)
stopifnot("regeneration" %in% names(r$skipped))
stopifnot(isTRUE(all.equal(r$analyses$density$result$total$mean_density_ha,20)))

# Different support areas between vegetation layers are valid.
s <- d
s$plant_category <- "Seedling"
s$sample_plot_size_m2 <- 25
s$dbh_cm <- NA_real_
r <- structure_analysis(rbind(d,s))
stopifnot("regeneration" %in% names(r$analyses),
          all(r$analyses$regeneration$result$total$plant_category == "Seedling"))
r <- structure_analysis(rbind(d,s), plant_category="Tree")
stopifnot("regeneration" %in% names(r$skipped))

# Omitted count column still defaults to one per observed stem.
z <- d[1:2, setdiff(names(d),"count")]
stopifnot(isTRUE(all.equal(forest_density(z)$result$total$mean_density_ha,20)))
