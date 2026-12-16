library(NepInventory)

if (all(vapply(c("shiny", "bslib", "DT", "openxlsx", "readxl"),
               requireNamespace, logical(1), quietly = TRUE))) {
  app <- getFromNamespace(".nepinventory_app", "NepInventory")()
  stopifnot(inherits(app, "shiny.appobj"))
  files <- c("Synthetic_01_Single_Forest.xlsx", "Synthetic_02_Two_Groups.xlsx",
             "Synthetic_03_Three_Groups.xlsx")
  d <- data.frame(plot_id = rep(c("P1","P2"), each = 3),
    species_name = rep(c("A","B","A"), 2),
    plant_category = rep(c("Tree","Tree","Seedling"), 2),
    count = c(1,2,5,2,1,10), sample_plot_size_m2 = rep(c(100,100,25),2),
    dbh_cm = c(10,20,NA,30,40,NA), height_m = c(6,10,NA,14,18,NA),
    group_type = rep(c("Control","Thinned"), each = 3))
  csv <- tempfile(fileext = ".csv")
  utils::write.csv(d, csv, row.names = FALSE, na = "")
  block_xlsx <- tempfile(fileext = ".xlsx")
  blocks <- do.call(rbind, lapply(seq_len(4), function(i) {
    z <- d
    z$plot_id <- paste0("B", i, "_", z$plot_id)
    z$group_block <- paste("Block", LETTERS[i])
    z$group_forest <- "Forest A"
    z$count[z$plant_category == "Tree"] <- z$count[z$plant_category == "Tree"] * i
    z
  }))
  template_path <- system.file("extdata", "NepInventory_Master_Template.xlsx", package = "NepInventory")
  fields <- c("plot_id", "species_name", "plant_category", "count", "sample_plot_size_m2",
              "dbh_cm", "height_m", "group_id", "group_block", "boundary_id",
              "boundary_area_ha", "tree_id", "family", "genus", "elevation_m",
              "x", "y", "epsg", "tree_quality")
  stopifnot(identical(openxlsx::getSheetNames(template_path), c("Inventory", "Field Guide")))
  blank <- readxl::read_excel(template_path)
  stopifnot(nrow(blank) == 0L, identical(names(blank), fields))
  # Fill the downloaded template, keep all unused fields blank, add another grouping field.
  filled <- as.data.frame(setNames(lapply(fields, function(nm) {
    if (nm %in% names(blocks)) blocks[[nm]] else rep(NA, nrow(blocks))
  }), fields))
  filled$group_forest <- blocks$group_forest
  template_wb <- openxlsx::loadWorkbook(template_path)
  openxlsx::writeData(template_wb, "Inventory", filled[, fields], startRow = 2,
                      colNames = FALSE)
  openxlsx::writeData(template_wb, "Inventory", filled["group_forest"],
                      startCol = length(fields) + 1L)
  openxlsx::saveWorkbook(template_wb, block_xlsx, overwrite = TRUE)
  bad <- tempfile(fileext = ".csv")
  utils::write.csv(data.frame(wrong_column = 1), bad, row.names = FALSE)
  shiny::testServer(app, {
    session$setInputs(source = "demo", category = "", width = 10,
                      chart = "Density", visual_category = "", open_module1 = 1)
    stopifnot(is.null(inventory_source()), is.null(result()))
    stopifnot(nrow(utils::read.csv(output$example_inventory)) == 12,
              identical(unname(tools::md5sum(output$template)), unname(tools::md5sum(template_path))))
    for (i in seq_along(files)) {
      session$setInputs(demo = files[i], load_demo = i)
      stopifnot(identical(inventory_source()$name, files[i]),
                is.data.frame(raw()), !inherits(prepared(), "error"),
                nrow(prepared()$records) > 0)
      stopifnot(nrow(raw()) == nrow(readxl::read_excel(system.file("extdata", files[i], package = "NepInventory"))))
      stopifnot(identical(unname(tools::md5sum(output$download_demo)),
                          unname(tools::md5sum(system.file("extdata", files[i], package = "NepInventory")))))
      expected_by <- list(character(), "group_id", "group_id")[[i]]
      expected_levels <- list(character(), c("Control", "Thinned"), c("Lower elevation", "Middle elevation", "Higher elevation"))[[i]]
      # Run immediately after loading the demo, without selecting grouping manually.
      stopifnot(identical(analysis_groups(), expected_by))
      summary_sheet <- if (length(expected_by)) "02_Group_Summary" else "02_Forest_Summary"
      session$setInputs(run = i, chart = "Density", sheet = summary_sheet)
      stopifnot(is.null(failure()), inherits(result(), "forest_structure_analysis"),
                identical(result()$settings$by, expected_by))
      stopifnot(identical(intersect(openxlsx::getSheetNames(workbook()), c("02_Group_Summary", "02_Forest_Summary")), summary_sheet))
      tab <- openxlsx::read.xlsx(workbook(), sheet = summary_sheet)
      v <- visual_data()
      if (length(expected_by)) {
        label <- "Group"
        stopifnot(identical(as.character(group_catalog()$group_id), expected_levels))
        stopifnot(expected_by %in% names(v$z), expected_by %in% v$keys,
                  setequal(v$z[[expected_by]], expected_levels),
                  label %in% names(tab),
                  setequal(tab[[label]], expected_levels),
                  all(vapply(expected_levels, function(g) any(grepl(g, v$labels, fixed = TRUE)), logical(1))),
                  grepl(label, analysis_scope(), fixed = TRUE))
        # Every supported chart must retain the chosen grouping column.
        for (chart in c("Density", "Basal area", "Diameter structure", "Species composition",
                        "Species density", "Species frequency", "Species basal area",
                        "Species dominance", "Importance Value Index", "Species diameter structure",
                        "Regeneration", "Species richness", "Shannon diversity", "Gini-Simpson diversity",
                        "Pielou evenness", "Mean DBH", "QMD", "Mean height")) {
          session$setInputs(chart = chart)
          z <- visual_data()
          stopifnot(expected_by %in% z$keys, setequal(z$z[[expected_by]], expected_levels),
                    length(unique(z$colors)) == length(expected_levels))
        }
        # Individual group views filter the existing results, not recalculate them.
        for (j in seq_along(expected_levels)) {
          session$setInputs(result_group = as.character(j), visual_group = as.character(j), chart = "Density")
          stopifnot(nrow(result_data()) > 0, all(result_data()$Group == expected_levels[j]),
                    nrow(visual_data()$z) > 0, all(visual_data()$z$group_id == expected_levels[j]))
        }
        session$setInputs(result_group = "", visual_group = "")
        stopifnot(setequal(result_data()$Group, expected_levels),
                  setequal(visual_data()$z$group_id, expected_levels))
        # Exported workbook remains complete regardless of display selection.
        for (sheet in setdiff(openxlsx::getSheetNames(workbook()), "01_Description")) {
          w <- openxlsx::read.xlsx(workbook(), sheet = sheet)
          stopifnot("Group" %in% names(w), setequal(w$Group, expected_levels))
        }
      } else {
        stopifnot(!any(grepl("^group_", names(v$z))), !"Group" %in% names(tab))
      }
    }
    # A user may still explicitly request the pooled summary.
    session$setInputs(pool_demo = TRUE, run = 4, chart = "Density", sheet = "02_Forest_Summary")
    stopifnot(is.null(failure()), length(result()$settings$by) == 0L,
              !"group_id" %in% names(visual_data()$z),
              "02_Forest_Summary" %in% openxlsx::getSheetNames(workbook()),
              !"02_Group_Summary" %in% openxlsx::getSheetNames(workbook()))
    session$setInputs(pool_demo = FALSE)
    session$setInputs(source = "upload", inventory = list(name = "inventory.csv", datapath = csv),
                      groups = "group_type")
    session$setInputs(run = 5, sheet = "02_Group_Summary")
    stopifnot(is.null(failure()), inherits(result(), "forest_structure_analysis"),
              file.exists(workbook()), "02_Group_Summary" %in% openxlsx::getSheetNames(workbook()))
    stopifnot(any(grepl("Completed:", output$status, fixed = TRUE)))
    session$setInputs(result_group = "1", visual_group = "1", chart = "Density")
    stopifnot(all(result_data()$Type == "Control"), all(visual_data()$z$group_type == "Control"))
    session$setInputs(result_group = "", visual_group = "")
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
                      sheet = "02_Group_Summary")
    stopifnot(all(visual_data()$z$species_name == "A"),
              all(visual_data()$z$plant_category == "Tree"))
    stopifnot(!is.null(output$preview), !is.null(output$quality_notes),
              !is.null(output$availability), !is.null(output$results),
              !is.null(output$overview), !is.null(output$validation),
              !is.null(output$download_ui))
    stopifnot(identical(unname(tools::md5sum(output$download)), unname(tools::md5sum(workbook()))))
    previous <- workbook()
    session$setInputs(category = "Tree")
    session$setInputs(run = 6)
    stopifnot(is.null(failure()), inherits(result(), "forest_structure_analysis"),
              all(result()$analyses$density$result$total$plant_category == "Tree"))
    unlink(previous)
    previous <- workbook()
    session$setInputs(inventory = list(name = "bad.csv", datapath = bad))
    session$setInputs(run = 7)
    stopifnot(inherits(prepared(), "error"), is.null(result()), !is.null(failure()),
              grepl("plot_id", failure(), fixed = TRUE))
    unlink(previous)
    session$setInputs(inventory = list(name = "bad.txt", datapath = bad))
    stopifnot(inherits(prepared(), "error"),
              grepl("CSV or Excel", conditionMessage(prepared()), fixed = TRUE))
    # Four management blocks use the same master input as the demos.
    session$setInputs(inventory = list(name = "blocks.xlsx", datapath = block_xlsx),
                      groups = "group_block", category = "", chart = "Density",
                      visual_category = "", visual_species = character(),
                      result_group = "", visual_group = "", sheet = "02_Group_Summary")
    stopifnot(identical(prepared()$group_columns, c("group_block", "group_forest")),
              nrow(raw()) == nrow(blocks))
    session$setInputs(run = 8)
    expected_blocks <- paste("Block", LETTERS[1:4])
    stopifnot(is.null(failure()), identical(result()$settings$by, "group_block"),
              identical(group_catalog()$group_block, expected_blocks),
              setequal(result_data()$Block, expected_blocks),
              setequal(visual_data()$z$group_block, expected_blocks))
    dens <- result()$analyses$density$result$total
    trees <- dens[dens$plant_category == "Tree", ]
    stopifnot(all(trees$mean_density_ha[match(expected_blocks, trees$group_block)] == 300 * seq_len(4)))
    session$setInputs(result_group = "4", visual_group = "4")
    stopifnot(nrow(result_data()) > 0L, all(result_data()$Block == "Block D"),
              nrow(visual_data()$z) > 0L, all(visual_data()$z$group_block == "Block D"))
    previous <- workbook()
    session$setInputs(groups = c("group_forest", "group_block"), result_group = "", visual_group = "")
    session$setInputs(run = 9)
    stopifnot(is.null(failure()), identical(result()$settings$by, c("group_forest", "group_block")),
              all(result_data()$Forest == "Forest A"), setequal(result_data()$Block, expected_blocks),
              setequal(visual_data()$z$group_block, expected_blocks))
    unlink(previous)
  })
  unlink(c(csv, bad, block_xlsx))
}
