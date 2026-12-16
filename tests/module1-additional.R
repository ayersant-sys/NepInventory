library(NepInventory)

eq <- function(x, y) stopifnot(isTRUE(all.equal(as.numeric(x), as.numeric(y), tolerance = 1e-8)))
expect_error <- function(expr, msg) {
  e <- tryCatch({force(expr); NULL}, error = identity)
  stopifnot(inherits(e, "error"), grepl(msg, conditionMessage(e), fixed = TRUE))
}
d <- data.frame(plot_id = c("P1","P1","P2","P2"),
                species_name = c("A","B","A","B"), count = c(2,1,4,3),
                sample_plot_size_m2 = 100, dbh_cm = c(10,20,30,40),
                height_m = c(5,10,15,20), genus = c("G","H","G","H"))
a <- structure_analysis(d)
eq(a$analyses$density$result$total$mean_density_ha, 500)
eq(a$analyses$composition$result$relative_abundance_pct, c(60,40))
eq(a$analyses$basal_area$result$total$mean_basal_area_ha,
   sum(pi*d$dbh_cm^2/40000*d$count) * 100/2)
eq(a$analyses$stand_structure$result$qmd_cm, sqrt(sum(d$count*d$dbh_cm^2)/sum(d$count)))
for (obj in a$analyses) stopifnot(length(capture.output(print(obj))) > 0)
stopifnot(length(capture.output(print(a))) > 0)
pdf <- tempfile(fileext = ".pdf")
grDevices::pdf(pdf)
for (nm in names(a$figure_specs)) {
  sp <- plot(a, which = nm)
  stopifnot(identical(sp, a$figure_specs[[nm]]))
}
stopifnot(identical(plot(a), a$figure_specs[[1]]))
expect_error(plot(a, which = "absent"), "Unknown figure")
grDevices::dev.off()
unlink(pdf)

# Alternative locally defined regeneration categories must be explicit.
r <- d
r$plant_category <- "Juvenile"
r$dbh_cm <- NA_real_
r$height_m <- NA_real_
r$sample_plot_size_m2 <- 25
expect_error(forest_regeneration(r), "No default regeneration categories")
expect_error(forest_regeneration(r, plant_category = "Unknown"), "Unknown regeneration category")
expect_error(forest_regeneration(r, plant_category = c("X","Y")), "Unknown regeneration categories")
rr <- forest_regeneration(r, plant_category = "Juvenile")
eq(rr$result$total$mean_density_ha, 2000)
stopifnot(length(capture.output(print(rr))) > 0)
r$plant_category <- "Seedlings"
s <- r
s$plant_category <- "Saplings"; s$sample_plot_size_m2 <- 50
g <- forest_regeneration(rbind(r,s))
eq(g$result$total$mean_density_ha[match(c("Seedlings","Saplings"),g$result$total$plant_category)], c(2000,1000))

# Data input and composition-only workflows without area or vegetation labels.
file <- tempfile(fileext = ".csv")
utils::write.csv(d, file, row.names = FALSE)
eq(forest_density(file)$result$total$mean_density_ha, 500)
unlink(file)
z <- d[c("plot_id","species_name","count")]
stopifnot(all(c("composition","frequency","diversity") %in% names(structure_analysis(z)$analyses)))
z$count <- 0
expect_error(forest_composition(z), "no positive-count")
expect_error(forest_frequency(z), "no positive-count")

if (requireNamespace("openxlsx", quietly = TRUE) && requireNamespace("readxl", quietly = TRUE)) {
  file <- tempfile(fileext = ".xlsx")
  openxlsx::write.xlsx(d, file)
  eq(forest_density(file)$result$total$mean_density_ha, 500)
  unlink(file)
  file <- tempfile(fileext = ".xlsx")
  export_module1(d, file)
  stopifnot("02_Forest_Summary" %in% openxlsx::getSheetNames(file))
  expect_error(export_module1(d, file, overwrite = FALSE), "exists")
  unlink(file)
}
