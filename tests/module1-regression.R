library(NepInventory)
d <- data.frame(plot_id = c("P1","P1","P2","P3"),
 species_name = c("A","B","A",NA), plant_category = "Tree",
 count = c(1,1,1,0), dbh_cm = c(10,20,30,NA),
 height_m = c(5,10,15,NA), sample_plot_size_m2 = 500)
eq <- function(x,y) stopifnot(isTRUE(all.equal(as.numeric(x),as.numeric(y), tolerance=1e-8)))
r <- structure_analysis(d)
stopifnot(all(c("density","basal_area","diversity","stand_structure","ivi") %in% names(r$analyses)))
a <- r$analyses
eq(a$density$result$total$mean_density_ha,20)
eq(a$density$result$total$sd_density_ha,20)
eq(a$basal_area$result$total$mean_basal_area_ha,20*pi*1400/40000/3)
eq(sum(a$ivi$result$ivi),300)
eq(a$diversity$result$mean_richness,1)
eq(a$diversity$result$mean_shannon,log(2)/3)
eq(a$diversity$result$n_pielou,1)
eq(a$diversity$result$mean_pielou,1)
stopifnot(is.na(a$diversity$result$se_pielou))
eq(a$diversity$pooled$richness,2)
eq(a$diversity$pooled$shannon,-sum(c(2/3,1/3)*log(c(2/3,1/3))))
s <- a$stand_structure
eq(s$result$mean_dbh_cm,20)
eq(s$plot_statistics$mean_mean_dbh_cm,22.5)
eq(s$plot_statistics$n_mean_dbh_cm,2)
eq(s$plot_statistics$mean_mean_height_m,11.25)
stopifnot(is.na(s$plot_summary$mean_dbh_cm[s$plot_summary$plot_id=="P3"]))
eq(sum(s$dbh_class_analysis$total$summary$mean_density_ha),20)
eq(sum(s$dbh_class_analysis$total$summary$mean_basal_area_ha),a$basal_area$result$total$mean_basal_area_ha)
if (requireNamespace("openxlsx",quietly=TRUE)) {
 f <- tempfile(fileext=".xlsx")
 export_module1(r,f)
 sheets <- openxlsx::getSheetNames(f)
 stopifnot(all(c("01_Description","02_Forest_Summary","03_Species_Composition","06_Diversity","10_Plot_Level") %in% sheets))
 z <- openxlsx::read.xlsx(f,sheet="06_Diversity",check.names=FALSE)
 stopifnot(nrow(z)==4, ncol(z)==8)
 unlink(f)
}
