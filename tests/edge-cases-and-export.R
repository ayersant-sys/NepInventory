library(NepInventory)
eq <- function(x,y) stopifnot(isTRUE(all.equal(as.numeric(x),as.numeric(y),tolerance=1e-8)))
expect_error <- function(expr, msg) {
  e <- tryCatch({force(expr); NULL}, error = identity)
  stopifnot(inherits(e,"error"),grepl(msg,conditionMessage(e),fixed=TRUE))
}
d <- data.frame(plot_id=c("P1","P2"), boundary_id=c("A","B"),
                boundary_area_ha=c(2,3), species_name=c("A","B"),
                sample_plot_size_m2=500, count=c(1,2),
                dbh_cm=c(10,20), height_m=c(5,9), plant_category="Tree")
expect_error(forest_structure(d, dbh_width=0), "dbh_width")
expect_error(forest_structure(d, dbh_breaks=c(0,20,10)), "strictly increasing")
expect_error(forest_structure(d, dbh_breaks=c(0,5)), "cover all")
expect_error(forest_structure(d[c("plot_id","species_name","count")]), "requires")
expect_error(forest_density(d, plant_category="absent"), "category")
z <- d
z$boundary_area_ha[1] <- -1
expect_error(structure_analysis(z),"boundary_area_ha")
expect_error(structure_analysis(d[FALSE,]),"no rows")
eq(forest_structure(d[c("plot_id","species_name","count","height_m")])$result$mean_height_m,(5+18)/3)
s <- forest_structure(d, dbh_breaks=c(0,10,20,30))
eq(sum(s$dbh_classes$stem_count),3)
eq(sum(s$dbh_class_analysis$total$summary$mean_density_ha),30)
a <- structure_analysis(d)
bad <- a; bad$figure_specs <- list()
expect_error(plot(bad),"No Module 1 figures")
bad <- a; bad$figure_specs[[1]]$type <- "not-supported"
expect_error(plot(bad),"Unsupported")
bad <- a; bad$figure_specs[[1]]$data[[bad$figure_specs[[1]]$y]] <- NA_real_
expect_error(plot(bad),"no plottable values")
if (requireNamespace("openxlsx",quietly=TRUE)) {
  f <- tempfile()
  p <- export_inventory_analysis(d, f, include_figures=FALSE)
  stopifnot(file.exists(p),endsWith(p,".xlsx"),
            all(c("README","DBH_Classes","Skipped_Analyses") %in% openxlsx::getSheetNames(p)))
  expect_error(export_inventory_analysis(a,p,overwrite=FALSE),"already exists")
  expect_error(export_inventory_analysis(a,NA_character_),"non-empty file path")
  unlink(p)
  sparse <- d[c("plot_id","species_name","count")]
  p <- export_inventory_analysis(sparse,tempfile(fileext=".xlsx"),include_figures=FALSE)
  message_sheet <- openxlsx::read.xlsx(p,sheet="DBH_Classes",colNames=FALSE)
  stopifnot(any(grepl("Not generated", unlist(message_sheet), fixed=TRUE)))
  unlink(p)
}

# Explicit sampled but empty plots are zeros, not missing observations.
empty <- d
empty$count <- 0
empty$species_name <- NA_character_
empty$dbh_cm <- NA_real_
empty$height_m <- NA_real_
den <- forest_density(empty)
eq(den$result$total$mean_density_ha, 0)
stopifnot(is.null(den$result$by_taxon), length(capture.output(print(den))) > 0)
ba <- forest_basal_area(empty)
eq(ba$result$total$mean_basal_area_ha, 0)
stopifnot(is.null(ba$result$by_taxon), nrow(ba$tree_data) == 0)
st <- forest_structure(empty, dbh_breaks = c(0,10,20))
eq(st$dbh_class_analysis$total$summary$mean_density_ha,c(0,0))
eq(st$dbh_class_analysis$total$summary$mean_basal_area_ha,c(0,0))
stopifnot(all(is.na(st$dbh_class_analysis$total$summary$relative_density_pct)))
z <- d
z$sample_plot_size_m2[1] <- NA_real_
expect_error(forest_basal_area(z), "Missing sample plot area")
z <- d
z$sample_plot_size_m2[1] <- 400
expect_error(forest_basal_area(z), "constant across plots")
expect_error(forest_density(d, by=1),"character vector")
expect_error(forest_density(d[setdiff(names(d),"plant_category")], plant_category="Tree"),"not supplied")
z <- d; z$plant_category <- NA_character_
expect_error(forest_regeneration(z),"non-missing")
q <- assess_inventory(data.frame(v=c(10,12)), forest_area_ha=100, plot_area_m2=500)
stopifnot(q$design == "srs", !q$inventory$guideline_met)
stopifnot(any(grepl("NOT MET", capture.output(print(q)), fixed=TRUE)))
