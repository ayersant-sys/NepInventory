library(NepInventory)

if (all(vapply(c("shiny", "bslib", "DT", "openxlsx", "readxl"),
               requireNamespace, logical(1), quietly = TRUE))) {
  app <- getFromNamespace(".nepinventory_app", "NepInventory")()
  stopifnot(inherits(app, "shiny.appobj"))
  files <- c("Synthetic_01_Single_Forest.xlsx", "Synthetic_02_Thinned_Control.xlsx",
             "Synthetic_03_Elevation_Gradient.xlsx")
  d <- data.frame(plot_id = rep(c("P1","P2"), each = 3),
    species_name = rep(c("A","B","A"), 2),
    plant_category = rep(c("Tree","Tree","Seedling"), 2),
    count = c(1,2,5,2,1,10), sample_plot_size_m2 = rep(c(100,100,25),2),
    dbh_cm = c(10,20,NA,30,40,NA), height_m = c(6,10,NA,14,18,NA),
    group_type = rep(c("Control","Thinned"), each = 3))
  csv <- tempfile(fileext = ".csv")
  utils::write.csv(d, csv, row.names = FALSE, na = "")
  bad <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(wrong_column = 1), bad, row.names = FALSE)
  shiny::testServer(app, {
    session$setInputs(source = "demo", category = "", width = 10,
                      chart = "Density", visual_category = "", open_module1 = 1)
    stopifnot(is.null(inventory_source()), is.null(result()))
    stopifnot(nrow(utils::read.csv(output$example_inventory)) == 12,
              nrow(utils::read.csv(output$template)) == 3)
    for (i in seq_along(files)) {
      session$setInputs(demo = files[i], load_demo = i)
      stopifnot(identical(inventory_source()$name, files[i]),
                is.data.frame(raw()), !inherits(prepared(), "error"),
                nrow(prepared()$records) > 0)
      stopifnot(nrow(raw()) == nrow(readxl::read_excel(system.file("extdata", files[i], package = "NepInventory"))))
      stopifnot(identical(unname(tools::md5sum(output$download_demo)),
                          unname(tools::md5sum(system.file("extdata", files[i], package = "NepInventory")))))
    }
    session$setInputs(source = "upload", inventory = list(name = "inventory.csv", datapath = csv),
                      groups = "group_type")
    session$setInputs(run = 1)
    stopifnot(is.null(failure()), inherits(result(), "forest_structure_analysis"),
              file.exists(workbook()), "02_Forest_Summary" %in% openxlsx::getSheetNames(workbook()))
    stopifnot(any(grepl("Completed:", output$status, fixed = TRUE)))
    obs <- result()$analyses$density$result$total
    stopifnot(all(obs$mean_density_ha[obs$plant_category == "Tree"] == 300),
              identical(sort(obs$mean_density_ha[obs$plant_category == "Seedling"]), c(2000,4000)))
    for (chart in c("Density", "Basal area", "Diameter structure", "Species composition",
                    "Species density", "Species frequency", "Species basal area", "Species dominance",
                    "Importance Value Index", "Species diameter structure", "Regeneration")) {
      session$setInputs(chart = chart)
      v <- visual_data()
      stopifnot(is.data.frame(v$z), nrow(v$z) > 0, all(is.finite(v$z[[v$field]])))
    }
    session$setInputs(chart = "Species density", visual_category = "Tree", visual_species = "A",
                      sheet = "02_Forest_Summary")
    stopifnot(all(visual_data()$z$species_name == "A"),
              all(visual_data()$z$plant_category == "Tree"))
    stopifnot(!is.null(output$preview), !is.null(output$quality_notes),
              !is.null(output$availability), !is.null(output$results),
              !is.null(output$overview), !is.null(output$validation),
              !is.null(output$download_ui))
    stopifnot(identical(unname(tools::md5sum(output$download)), unname(tools::md5sum(workbook()))))
    previous <- workbook()
    session$setInputs(category = "Tree")
    session$setInputs(run = 2)
    stopifnot(is.null(failure()), inherits(result(), "forest_structure_analysis"),
              all(result()$analyses$density$result$total$plant_category == "Tree"))
    unlink(previous)
    previous <- workbook()
    session$setInputs(inventory = list(name = "bad.csv", datapath = bad))
    session$setInputs(run = 3)
    stopifnot(inherits(prepared(), "error"), is.null(result()), !is.null(failure()),
              grepl("plot_id", failure(), fixed = TRUE))
    unlink(previous)
    session$setInputs(inventory = list(name = "bad.txt", datapath = bad))
    stopifnot(inherits(prepared(), "error"),
              grepl("CSV or Excel", conditionMessage(prepared()), fixed = TRUE))
  })
  unlink(c(csv, bad))
}
