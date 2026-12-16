# Internal state for the local GUI process.
.nepinventory_gui <- new.env(parent = emptyenv())

#' Launch the NepInventory graphical interface
#' @param launch.browser Open the application in a browser. If FALSE,
#'   run in the foreground without opening a browser.
#' @return Invisibly, the background process when launched in a browser,
#'   or the Shiny application result in foreground mode.
#' @details The default launch keeps the R console available. Closing the
#'   last connected browser tab stops the local server after a short delay.
#' @export
launch_nepinventory <- function(launch.browser = TRUE) {
  for (pkg in c("shiny", "bslib", "DT", "openxlsx")) {
    if (!requireNamespace(pkg, quietly = TRUE))
      stop("Install the optional package: ", pkg, call. = FALSE)
  }
  if (!isTRUE(launch.browser))
    return(invisible(.run_nepinventory(launch.browser = FALSE)))

  for (pkg in c("callr", "httpuv", "later")) {
    if (!requireNamespace(pkg, quietly = TRUE))
      stop("Install the optional package: ", pkg, call. = FALSE)
  }
  state <- .nepinventory_gui
  if (!is.null(state$process) && state$process$is_alive()) {
    utils::browseURL(state$url)
    return(invisible(state$process))
  }
  if (!is.null(state$log)) unlink(state$log)
  port <- httpuv::randomPort()
  url <- sprintf("http://127.0.0.1:%d", port)
  log <- tempfile("nepinventory-", fileext = ".log")
  process <- callr::r_bg(function(port) {
    run <- utils::getFromNamespace(".run_nepinventory", "NepInventory")
    run(launch.browser = FALSE, port = port, auto_stop = TRUE)
  }, args = list(port = port), supervise = TRUE,
  stdout = log, stderr = "2>&1")
  ready <- FALSE
  on.exit(if (!ready && process$is_alive()) process$kill(), add = TRUE)
  deadline <- Sys.time() + 30
  repeat {
    if (!process$is_alive()) break
    lines <- if (file.exists(log)) readLines(log, warn = FALSE) else character()
    if (any(grepl(paste0("Listening on ", url), lines, fixed = TRUE))) {
      ready <- TRUE
      break
    }
    if (Sys.time() >= deadline) break
    Sys.sleep(0.1)
  }
  if (!ready) {
    details <- if (file.exists(log)) paste(utils::tail(readLines(log, warn = FALSE), 10), collapse = "\n") else ""
    stop("NepInventory GUI could not start.\n", details, call. = FALSE)
  }
  state$process <- process
  state$url <- url
  state$log <- log
  utils::browseURL(url)
  invisible(process)
}

.run_nepinventory <- function(launch.browser = FALSE, port = NULL,
                              auto_stop = FALSE) {
  app <- .nepinventory_app(auto_stop = auto_stop)
  shiny::runApp(app, launch.browser = launch.browser, host = "127.0.0.1",
                port = port)
}

# Construct the app separately so its server can be tested without a browser.
.nepinventory_app <- function(auto_stop = FALSE) {
  for (pkg in c("shiny", "bslib", "DT", "openxlsx")) {
    if (!requireNamespace(pkg, quietly = TRUE))
      stop("Install the optional package: ", pkg, call. = FALSE)
  }
  logo_dir <- system.file("www", package = "NepInventory")
  has_logo <- nzchar(logo_dir) && file.exists(file.path(logo_dir, "logo.png"))
  if (has_logo) shiny::addResourcePath("nepinventory-assets", logo_dir)
  module_card <- function(number, name, description, available = FALSE) {
    shiny::column(4, shiny::div(class = paste("ni-module", if (available) "ni-ready" else ""),
      shiny::div(class = "ni-step", shiny::icon(c("tree", "clipboard-list", "mountain", "chart-line", "chart-bar", "map")[number]), " ", paste("Module", number)),
      shiny::h4(name), shiny::p(description),
      if (available) shiny::actionButton("open_module1", "Open module", class = "btn-primary")
      else shiny::tags$span(class = "ni-planned", shiny::icon("lock"), " Coming soon")))
  }
  demo_files <- c("Demo 1 - Single group" = "Synthetic_01_Single_Forest.xlsx",
    "Demo 2 - Two groups" = "Synthetic_02_Two_Groups.xlsx",
    "Demo 3 - Multiple groups" = "Synthetic_03_Three_Groups.xlsx")
  ui <- shiny::fluidPage(
    theme = bslib::bs_theme(version = 5, primary = "#246343"),
    shiny::tags$head(shiny::tags$style(shiny::HTML("
      body { background: #eef3ef; color: #20352b; font-size: 17px; }
      .ni-header { background: #173f30; color: white; padding: 16px 28px; margin: 0 -12px 20px; display: flex; align-items: center; gap: 22px; background: linear-gradient(110deg,#073d29,#20583e); }
      .ni-header h1 { font-size: 36px; font-weight: 700; margin: 0 0 4px; }
      .ni-header p { margin: 0; color: #dcebe2; }
      .well { background: white; border: 1px solid #dce5df; border-radius: 10px; padding: 20px; }
      .tab-content { background: white; padding: 22px; border: 1px solid #dce5df; border-top: 0; border-radius: 0 0 10px 10px; min-height: 460px; }
      .nav-tabs .nav-link { padding: 12px 18px; font-weight: 500; }
      .ni-step { font-size: 14px; text-transform: uppercase; letter-spacing: 1px; color: #527061; font-weight: 700; margin: 12px 0; }
      .ni-kpi { background: #f4f7f5; border: 1px solid #dce5df; padding: 16px; border-radius: 8px; margin-bottom: 16px; }
      .ni-kpi strong { display: block; font-size: 32px; }
      .ni-help { color: #52665b; font-size: 15px; }
      #run { width: 100%; font-weight: 600; }
      pre { white-space: pre-wrap; font-size: 15px; }
      .ni-logo { width: 104px; height: auto; flex-shrink: 0; }
      .ni-header small { font-size: 15px; }
      .well { box-shadow: 0 3px 14px #173f3010; }
      .well hr { margin: 14px 0; }
      .well .form-group { margin-bottom: 14px; }
      .form-control, .form-select, .selectize-input, .selectize-dropdown, .btn { font-size: 16px; }
      .ni-kpi { background: white; border-top: 4px solid #347b53; box-shadow: 0 2px 8px #173f3010; }
      .nav-tabs .nav-link.active { color: #155438; border-top: 3px solid #347b53; font-weight: 700; }
      table.dataTable { font-size: 16px; }
      table.dataTable thead th { background: #e7efe9; color: #173f30; }
      .ni-chart-controls { background: #eef3ef; padding: 16px; border-radius: 8px; margin-bottom: 20px; }
      .ni-chart-controls .shiny-input-container { width: 100%; }
      #run { padding: 10px; }
      .ni-module { background: white; border: 1px solid #dce5df; border-radius: 10px; padding: 22px; margin-bottom: 18px; min-height: 235px; box-shadow: 0 3px 12px #173f3010; }
      .ni-module h4 { font-size: 21px; font-weight: 650; }
      .ni-planned { color: #52665b; font-size: 15px; }
      .ni-welcome { padding: 4px 0 10px; } .ni-welcome h2 { font-size: 27px; } .ni-workflow { display: flex; flex-wrap: wrap; gap: 12px; justify-content: space-between; background: #eef3ef; padding: 12px 18px; border-radius: 8px; margin-bottom: 16px; } .ni-workflow span { font-weight: 500; } .ni-module { min-height: 190px; padding: 16px; display: flex; flex-direction: column; } .ni-module .ni-step { margin: 0 0 10px; } .ni-module p { flex: 1; } .ni-module .btn { align-self: flex-start; } .ni-ready { border-top: 3px solid #347b53; } .ni-logo { width: 136px; }
      .ni-version { margin-left: auto; text-align: right; } .ni-version strong, .ni-version small, .ni-version a { display: block; margin: 4px 0; } .ni-version a { color: #dcebe2; } .ni-header { min-height: 145px; } .ni-logo { width: 136px; } @media(max-width: 700px) { .ni-version { display: none; } }
      .ni-footer { border-top: 1px solid #cbdad0; padding: 18px 8px; margin-top: 24px; color: #52665b; font-size: 15px; }
      .well { padding: 14px 18px; }
      .well .ni-step { margin: 6px 0; }
      .well .form-group { margin-bottom: 10px; }
      .well hr { margin: 10px 0; }
      @media(max-width: 700px) { .ni-logo { width: 72px; } .ni-header h1 { font-size: 28px; } }

    "))),
    shiny::div(class = "ni-header",
      if (has_logo) shiny::tags$img(src = "nepinventory-assets/logo.png", class = "ni-logo", alt = "NepInventory logo"),
      shiny::div(shiny::h1("NepInventory"),
        shiny::p("Forest Inventory and Resource Assessment"),
        shiny::tags$small("From field measurements to informed forest management")),
      shiny::div(class = "ni-version",
        shiny::tags$strong("Santosh Ayer & Kishor Prasad Bhatta"),
        shiny::tags$small(paste("R package | Version", utils::packageVersion("NepInventory"))),
        shiny::tags$a(href = "https://github.com/ayersant-sys/NepInventory", target = "_blank",
          rel = "noopener noreferrer", "GitHub repository"))),
    shiny::tabsetPanel(id = "main_navigation",
      shiny::tabPanel("Home", value = "home",
        shiny::div(class = "ni-welcome", shiny::h2("Welcome to NepInventory"),
          shiny::p("Select an available module to analyze your standardized forest inventory.")),
        shiny::div(class = "ni-workflow", lapply(seq_along(c("Upload inventory", "Check data quality", "Analyze", "Explore results", "Export tables")), function(i) shiny::tags$span(shiny::icon(c("file-excel", "check-circle", "calculator", "chart-bar", "download")[i]), " ", c("Upload inventory", "Check data quality", "Analyze", "Explore results", "Export tables")[i]))),
        shiny::fluidRow(
          module_card(1, "Forest Structure, Composition & Diversity", "Species composition, density, basal area, diversity, diameter structure and regeneration.", TRUE),
          module_card(2, "Community Forest Operational Planning", "Inventory summaries, growing stock, biomass and carbon estimation to support community forest operational planning in Nepal."),
          module_card(3, "Forest\u2013Environment Relationships", "Relationships between forest structure, species composition, regeneration and environmental gradients.")),
        shiny::fluidRow(
          module_card(4, "Statistical Analysis & Modelling", "Guided statistical comparisons, hypothesis testing, regression and modelling of forest inventory data."),
          module_card(5, "Inventory Adequacy & Sampling Precision", "Sampling intensity, inventory precision, uncertainty and sample size assessment."),
          module_card(6, "Spatial Analysis & Mapping", "Study area maps, forest boundaries, sampling plot locations and spatial visualization of inventory attributes."))),
      shiny::tabPanel("Module 1: Forest Structure, Composition & Diversity", value = "module1",
    shiny::sidebarLayout(
      shiny::sidebarPanel(
        shiny::div(class = "ni-step", "01 / Inventory input"),
        shiny::conditionalPanel("input.source === 'upload'", shiny::fileInput("inventory", "Upload inventory", accept = c(".csv", ".xlsx", ".xls"))),
        shiny::radioButtons("source", "Data source", choices = c("Upload inventory" = "upload", "Demonstration data" = "demo")),
        shiny::conditionalPanel("input.source === 'demo'",
          shiny::selectInput("demo", "Demonstration dataset", choices = demo_files),
          shiny::actionButton("load_demo", "Load demo data"),
          shiny::downloadButton("download_demo", "Download sample dataset"),
          shiny::p(class = "ni-help", "Synthetic examples only; your own inventory can have any number of groups.")),
        shiny::downloadButton("template", "Download master Excel template"),
        shiny::hr(),
        shiny::div(class = "ni-step", "02 / Analysis settings"),
        shiny::conditionalPanel("input.source === 'upload'",
          shiny::selectizeInput("groups", "Grouping variables", choices = NULL, multiple = TRUE),
          shiny::p(class = "ni-help", "Select columns beginning with group_ (e.g., group_block). Any number of group values is supported. Leave grouping empty for an overall analysis.")),
        shiny::conditionalPanel("input.source === 'demo'", shiny::uiOutput("demo_grouping")),
        shiny::selectInput("category", "Vegetation category", choices = c("All categories" = "")),
        shiny::numericInput("width", "DBH class width (cm)", value = 10, min = 1),
        shiny::p(class = "ni-help", "Change settings and run again to update results."),
        shiny::actionButton("run", "Run analysis", class = "btn-primary"),
        shiny::hr(),
        shiny::div(class = "ni-step", "03 / Export"),
        shiny::uiOutput("download_ui"),
        width = 3
      ),
      shiny::mainPanel(
        shiny::tabsetPanel(id = "tabs",
          shiny::tabPanel("Data input", shiny::h4("Inventory overview"), shiny::uiOutput("overview"), shiny::p(class = "ni-help", "Upload a CSV or Excel inventory. Excel data must be on the first worksheet. The master template includes a blank Inventory sheet and a separate Field Guide."), shiny::h5("Inventory preview"), DT::DTOutput("preview")),
          shiny::tabPanel("Data Quality & Readiness", value = "quality", shiny::h4("Data quality and analysis readiness"), shiny::p("Check input requirements before analysis. These checks do not establish sampling adequacy or field measurement accuracy."), shiny::uiOutput("validation"), shiny::h5("Input observations"), DT::DTOutput("quality_notes"), shiny::h5("Module 1 analysis readiness"), DT::DTOutput("availability"), shiny::p(class = "ni-help", "Potential availability is based on the uploaded inventory, not the selected analysis settings. Final eligibility is checked when analysis runs.")),
          shiny::tabPanel("Results", shiny::verbatimTextOutput("status"),
            shiny::fluidRow(shiny::column(6, shiny::selectInput("sheet", "Result table", choices = NULL)),
              shiny::column(6, shiny::uiOutput("result_group_ui"))), DT::DTOutput("results")),
          shiny::tabPanel("Visual summary",
            shiny::h4("Explore inventory results"),
            shiny::textOutput("visual_scope"),
            shiny::div(class = "ni-chart-controls", shiny::uiOutput("visual_group_ui"), shiny::fluidRow(shiny::column(4, shiny::selectInput("chart", "Attribute", choices = c("Density", "Basal area", "Diameter structure", "Species composition", "Species density", "Species frequency", "Species basal area", "Species dominance", "Importance Value Index", "Species diameter structure", "Regeneration", "Species richness", "Shannon diversity", "Gini-Simpson diversity", "Pielou evenness", "Mean DBH", "QMD", "Mean height"))),
            shiny::column(4, shiny::selectInput("visual_category", "Display category", choices = c("All" = ""))),
            shiny::column(4, shiny::selectizeInput("visual_species", "Display species (optional)", choices = NULL, multiple = TRUE)))),
            shiny::plotOutput("visual", height = "auto"))
        ), width = 9
      )
    )),
      shiny::tabPanel("Help & Documentation", shiny::h3("Getting started"),
        shiny::p("Download the master Excel template from Module 1. Fill the Inventory sheet and consult the Field Guide for required and optional fields. Keep the Inventory sheet first. Use one row per tree or aggregated regeneration record, record sampled empty plots with count = 0, and supply sample_plot_size_m2 for area-standardized analyses. Add group_ columns as needed; unused blank grouping fields are ignored."),
        shiny::p("Upload your file, review data quality, choose grouping and diameter class width, then run analysis. Download the Excel tables after reviewing results."),
        shiny::downloadButton("example_inventory", "Download example inventory"),
        shiny::p("Full scientific documentation and citation guidance are forthcoming.")),
      shiny::tabPanel("About", shiny::h3("About NepInventory"),
        shiny::p("Developed by Santosh Ayer and Kishor Prasad Bhatta. Scientific documentation and citation guidance are under development."),
        shiny::tags$a(href = "https://github.com/ayersant-sys/NepInventory", target = "_blank", rel = "noopener noreferrer", "GitHub repository"))),
    shiny::div(class = "ni-footer", "NepInventory | Santosh Ayer & Kishor Prasad Bhatta | ",
      shiny::tags$a(href = "https://github.com/ayersant-sys/NepInventory", target = "_blank", rel = "noopener noreferrer", "GitHub"))
  )
  active_sessions <- 0L
  session_generation <- 0L
  server <- function(input, output, session) {
    if (auto_stop) {
      active_sessions <<- active_sessions + 1L
      session_generation <<- session_generation + 1L
      session$onSessionEnded(function() {
        active_sessions <<- active_sessions - 1L
        generation <- session_generation
        later::later(function() {
          if (active_sessions == 0L && session_generation == generation)
            shiny::stopApp()
        }, delay = 5)
      })
    }
    shiny::observeEvent(input$open_module1, shiny::updateTabsetPanel(session, "main_navigation", selected = "module1"))
    output$example_inventory <- shiny::downloadHandler(filename = function() "NepInventory_example.csv",
      content = function(file) {
        d <- data.frame(plot_id = rep(c("P1", "P2", "P3"), each = 4),
          species_name = rep(c("Shorea robusta", "Schima wallichii", "Shorea robusta", "Schima wallichii"), 3),
          plant_category = rep(c("Tree", "Tree", "Sapling", "Seedling"), 3),
          count = c(1,1,4,12,1,1,6,8,1,1,3,15),
          sample_plot_size_m2 = rep(c(500,500,100,25), 3),
          dbh_cm = c(25,18,NA,NA,32,21,NA,NA,19,28,NA,NA),
          height_m = c(15,12,NA,NA,19,14,NA,NA,11,17,NA,NA))
        utils::write.csv(d, file, row.names = FALSE, na = "")
      })
    result <- shiny::reactiveVal(NULL)
    group_catalog <- shiny::reactiveVal(NULL)
    group_label <- function(x) {
      ifelse(x == "group_id", "Group", tools::toTitleCase(gsub("_", " ", sub("^group_", "", x))))
    }
    group_names <- function(z) {
      if (nrow(z) == 0L) return(character())
      if (ncol(z) == 1L) return(as.character(z[[1]]))
      apply(z, 1, paste, collapse = " / ")
    }
    group_selector <- function(id) {
      g <- group_catalog()
      if (!is.data.frame(g) || !nrow(g)) return(NULL)
      shiny::selectInput(id, "Display group", choices = c("All groups" = "",
        stats::setNames(as.character(seq_len(nrow(g))), group_names(g))), selected = "")
    }
    group_index <- function(z, cols) {
      g <- group_catalog()
      if (!is.data.frame(g) || !length(cols) || !all(cols %in% names(z))) return(rep(NA_integer_, nrow(z)))
      idx <- rep(NA_integer_, nrow(z))
      for (i in seq_len(nrow(g))) {
        keep <- rep(TRUE, nrow(z))
        for (j in seq_along(cols)) keep <- keep & !is.na(z[[cols[j]]]) &
          as.character(z[[cols[j]]]) == as.character(g[[j]][i])
        idx[which(keep)] <- i
      }
      idx
    }
    filter_group <- function(z, selection, cols) {
      g <- group_catalog()
      if (is.null(selection) || !nzchar(selection) || !is.data.frame(g) || !all(cols %in% names(z))) return(z)
      i <- match(selection, as.character(seq_len(nrow(g))))
      if (is.na(i)) return(z)
      z[which(group_index(z, cols) == i), , drop = FALSE]
    }
    workbook <- shiny::reactiveVal(NULL)
    failure <- shiny::reactiveVal(NULL)
    active_demo <- shiny::reactiveVal(NULL)
    demo_path <- function(name) {
      stopifnot(name %in% unname(demo_files))
      path <- system.file("extdata", name, package = "NepInventory")
      if (!nzchar(path)) stop("Demo file not found. Reinstall NepInventory.")
      path
    }
    shiny::observeEvent(input$load_demo, {
      active_demo(input$demo)
      shiny::updateTabsetPanel(session, "tabs", selected = "Data input")
    })
    output$download_demo <- shiny::downloadHandler(filename = function() input$demo,
      content = function(file) { if (!file.copy(demo_path(input$demo), file, overwrite = TRUE)) stop("Download failed.") })
    inventory_source <- shiny::reactive({
      if (identical(input$source, "demo")) {
        name <- active_demo()
        if (is.null(name)) return(NULL)
        return(list(name = name, datapath = demo_path(name)))
      }
      input$inventory
    })
    raw <- shiny::reactive({
      src <- inventory_source()
      shiny::req(src)
      ext <- tolower(tools::file_ext(src$name))
      path <- src$datapath
      if (ext == "csv") return(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE))
      if (!ext %in% c("xlsx", "xls")) stop("Upload a CSV or Excel file.")
      if (!requireNamespace("readxl", quietly = TRUE)) stop("Install readxl to import Excel files.")
      as.data.frame(readxl::read_excel(path))
    })
    prepared <- shiny::reactive(tryCatch(.prepare_longform_inventory(raw()), error = function(e) e))
    shiny::observeEvent(inventory_source(), {
      result(NULL); workbook(NULL); failure(NULL); group_catalog(NULL)
      if (is.null(inventory_source())) {
        shiny::updateSelectizeInput(session, "groups", choices = character(), selected = character())
        shiny::updateSelectInput(session, "category", choices = c("All categories" = ""))
        return()
      }
      p <- prepared()
      if (inherits(p, "error")) {
        shiny::updateSelectizeInput(session, "groups", choices = character(), selected = character())
        shiny::updateSelectInput(session, "category", choices = c("All categories" = ""))
      } else {
        shiny::updateSelectizeInput(session, "groups", choices = p$group_columns, selected = character())
        cats <- sort(unique(stats::na.omit(p$records$plant_category)))
        shiny::updateSelectInput(session, "category", choices = c("All categories" = "", cats), selected = "")
      }
    }, ignoreNULL = FALSE)
    output$demo_grouping <- shiny::renderUI({
      shiny::req(identical(input$source, "demo"), inventory_source())
      p <- prepared()
      if (inherits(p, "error")) return(NULL)
      if (!length(p$group_columns)) return(shiny::p(class = "ni-help", "Analysis: single forest (overall)."))
      shiny::tagList(
        shiny::p(class = "ni-help", paste("Groups:", paste(group_names(unique(p$records[, p$group_columns, drop = FALSE])), collapse = ", "))),
        shiny::checkboxInput("pool_demo", "Pool all groups (overall analysis)", value = FALSE))
    })
    analysis_groups <- shiny::reactive({
      if (!identical(input$source, "demo")) return(input$groups)
      p <- prepared()
      shiny::req(!inherits(p, "error"))
      if (isTRUE(input$pool_demo)) return(character())
      p$group_columns
    })
    output$overview <- shiny::renderUI({
      if (is.null(inventory_source())) return(shiny::p("Upload an inventory or load demo data."))
      p <- prepared()
      if (inherits(p, "error")) return(shiny::p("Review the Data Quality & Readiness tab to correct the input."))
      kpi <- function(label, value) shiny::column(3, shiny::div(class = "ni-kpi", shiny::tags$small(label), shiny::strong(value)))
      shiny::tagList(shiny::p(paste("Active inventory:", inventory_source()$name)),
      shiny::fluidRow(kpi("Records", nrow(p$records)), kpi("Sampled plots", nrow(p$plots)),
        kpi("Species recorded", length(unique(stats::na.omit(p$records$species_name)))),
        kpi("Grouping variables", length(p$group_columns))))
    })
    output$preview <- DT::renderDT({
      DT::datatable(raw(), options = list(scrollX = TRUE, pageLength = 10), rownames = FALSE)
    })
    output$validation <- shiny::renderUI({
      if (is.null(inventory_source())) return(shiny::div(class = "alert alert-secondary", "Upload an inventory to begin checking data quality."))
      p <- prepared()
      if (inherits(p, "error")) return(shiny::div(class = "alert alert-danger",
        shiny::strong("Input error: correction required"), shiny::p(conditionMessage(p))))
      shiny::div(class = "alert alert-success", shiny::strong("Basic input checks passed"),
        shiny::p(paste(nrow(p$records), "records across", nrow(p$plots), "sampled plots. Analysis-specific requirements still apply.")))
    })
    output$quality_notes <- DT::renderDT({
      shiny::req(inventory_source())
      p <- prepared()
      shiny::validate(shiny::need(!inherits(p, "error"), "Correct the input error first."))
      d <- p$records
      positive <- !is.na(d$count) & d$count > 0
      fields <- c("sample_plot_size_m2", "dbh_cm", "height_m", "plant_category")
      notes <- c("Required for area-standardized estimates, including sampled empty plots.",
        "Required for basal area and diameter structure; may be intentionally absent for regeneration.",
        "Required for height summaries; may be intentionally absent for regeneration.",
        "Needed to distinguish vegetation layers and identify regeneration.")
      missing <- vapply(fields, function(f) if (f %in% names(d)) sum(is.na(d[[f]])) else nrow(d), integer(1))
      z <- data.frame(Field = fields, Missing_records = missing,
        Status = ifelse(missing == 0, "Present", ifelse(missing == nrow(d), "Not supplied", "Partly supplied")),
        Interpretation = notes, check.names = FALSE)
      z <- rbind(z, data.frame(Field = "count", Missing_records = sum(is.na(d$count)),
        Status = if (anyNA(d$count)) "Review" else "Present after preparation",
        Interpretation = if (!"count" %in% names(raw())) "Count defaults to one per record." else "Preparation may default missing counts to one for identified records. Review original counts."))
      DT::datatable(z, rownames = FALSE, options = list(dom = "t", paging = FALSE, scrollX = TRUE))
    })
    output$availability <- DT::renderDT({
      shiny::req(inventory_source())
      p <- prepared()
      shiny::validate(shiny::need(!inherits(p, "error"), "Correct input errors first."))
      a <- p$availability$analyses
      keys <- c("composition", "density", "frequency", "basal_area", "ivi", "diversity", "stand_structure", "regeneration")
      labels <- c("Species composition", "Density", "Frequency", "Basal area and dominance", "Importance Value Index", "Diversity", "Stand structure", "Regeneration")
      requirements <- c("Species and positive counts", "Species, counts and plot area", "Species and plot identity", "DBH and plot area", "Species, counts, DBH and plot area", "Species and counts", "DBH or height", "Species, counts, plot area and regeneration categories")
      ready <- vapply(keys, function(k) isTRUE(a[[k]]), logical(1))
      d <- p$records
      ready[keys == "regeneration"] <- ready[keys == "regeneration"] && any(tolower(trimws(as.character(d$plant_category))) %in% c("seedling", "sapling", "regeneration", "regen", "seedlings", "saplings"))
      z <- data.frame(Analysis = labels, Status = ifelse(ready, "Potentially available", "Requirements not detected"), Requirements = requirements)
      DT::formatStyle(DT::datatable(z, rownames = FALSE, options = list(dom = "t", paging = FALSE, scrollX = TRUE)),
        "Status", color = DT::styleEqual(c("Potentially available", "Requirements not detected"), c("#246343", "#805500")))
    })
    shiny::observeEvent(input$run, {
      shiny::req(inventory_source())
      result(NULL); workbook(NULL); failure(NULL); group_catalog(NULL)
      p <- prepared()
      if (inherits(p, "error")) { failure(conditionMessage(p)); shiny::updateTabsetPanel(session, "tabs", selected = "quality"); return() }
      tryCatch({
        shiny::withProgress(message = "Analyzing inventory", value = 0, {
          d <- p$records
          if (nzchar(input$category)) d <- d[!is.na(d$plant_category) & d$plant_category == input$category, , drop = FALSE]
          r <- structure_analysis(d, by = analysis_groups(), dbh_width = input$width)
          shiny::incProgress(0.6)
          f <- tempfile(fileext = ".xlsx")
          export_module1(r, f)
          by <- r$settings$by
          if (length(by)) {
            g <- unique(d[, by, drop = FALSE])
            group_catalog(g)
          }
          workbook(f); result(r)
          cats <- sort(unique(stats::na.omit(d$plant_category)))
          shiny::updateSelectInput(session, "visual_category", choices = c("All" = "", cats), selected = "")
          shiny::updateSelectizeInput(session, "visual_species", choices = sort(unique(stats::na.omit(d$species_name))), selected = character())
          sheets <- openxlsx::getSheetNames(f)
          labels <- gsub("_", " ", sub("^[0-9]+_", "", sheets))
          summary_sheet <- if (length(by)) "02_Group_Summary" else "02_Forest_Summary"
          shiny::updateSelectInput(session, "sheet", choices = stats::setNames(sheets, labels),
            selected = if (summary_sheet %in% sheets) summary_sheet else sheets[1])
          shiny::updateTabsetPanel(session, "tabs", selected = "Results")
        })
      }, error = function(e) { failure(conditionMessage(e)); shiny::updateTabsetPanel(session, "tabs", selected = "Results") })
    })
    analysis_scope <- shiny::reactive({
      shiny::req(result())
      by <- result()$settings$by
      if (length(by)) paste0("Analysis grouped by: ", paste(group_label(by), collapse = ", "),
        " (", nrow(group_catalog()), " groups)") else "Analysis: overall (not grouped)."
    })
    output$visual_scope <- shiny::renderText(analysis_scope())
    output$status <- shiny::renderText({
      if (!is.null(failure())) return(paste("Analysis failed:", failure()))
      r <- result()
      if (is.null(r)) return("Upload an inventory and run analysis.")
      paste(analysis_scope(), paste(utils::capture.output(print(r)), collapse = "\n"), sep = "\n")
    })
    result_table <- shiny::reactive({
      shiny::req(workbook(), input$sheet)
      openxlsx::read.xlsx(workbook(), sheet = input$sheet, check.names = FALSE)
    })
    output$result_group_ui <- shiny::renderUI({
      shiny::req(result())
      by <- result()$settings$by
      if (!length(by) || !all(group_label(by) %in% names(result_table()))) return(NULL)
      group_selector("result_group")
    })
    output$visual_group_ui <- shiny::renderUI({
      shiny::req(result())
      group_selector("visual_group")
    })
    result_data <- shiny::reactive({
      z <- result_table()
      by <- result()$settings$by
      if (!length(by)) return(z)
      filter_group(z, input$result_group, group_label(by))
    })
    output$results <- DT::renderDT({
      DT::datatable(result_data(), rownames = FALSE, options = list(scrollX = TRUE, pageLength = 15))
    })
    visual_data <- shiny::reactive({
      shiny::req(result())
      a <- result()$analyses
      spec <- switch(input$chart,
        "Density" = list(a$density$result$total, "mean_density_ha", "Stems/ha"),
        "Basal area" = list(a$basal_area$result$total, "mean_basal_area_ha", "Basal area (m2/ha)"),
        "Diameter structure" = list(a$stand_structure$dbh_class_analysis$total$summary, "mean_density_ha", "Stems/ha"),
        "Species composition" = list(a$composition$result, "relative_abundance_pct", "Relative abundance (%)"),
        "Species density" = list(a$density$result$by_taxon, "mean_density_ha", "Stems/ha"),
        "Species frequency" = list(a$frequency$result, "frequency_pct", "Frequency (%)"),
        "Species basal area" = list(a$basal_area$result$by_taxon, "mean_basal_area_ha", "Basal area (m2/ha)"),
        "Species dominance" = list(a$basal_area$result$by_taxon, "relative_dominance_pct", "Relative dominance (%)"),
        "Importance Value Index" = list(a$ivi$result, "ivi", "IVI"),
        "Species diameter structure" = list(a$stand_structure$dbh_class_analysis$by_species$summary, "mean_density_ha", "Stems/ha"),
        "Regeneration" = list(a$regeneration$result$by_taxon, "mean_density_ha", "Stems/ha"),
        "Species richness" = list(a$diversity$result, "mean_richness", "Mean richness (species/plot)"),
        "Shannon diversity" = list(a$diversity$result, "mean_shannon", "Mean Shannon index"),
        "Gini-Simpson diversity" = list(a$diversity$result, "mean_simpson", "Mean Gini-Simpson index"),
        "Pielou evenness" = list(a$diversity$result, "mean_pielou", "Mean Pielou index"),
        "Mean DBH" = list(a$stand_structure$result, "mean_dbh_cm", "Mean DBH (cm; pooled stems)"),
        "QMD" = list(a$stand_structure$result, "qmd_cm", "QMD (cm; pooled stems)"),
        "Mean height" = list(a$stand_structure$result, "mean_height_m", "Mean height (m; pooled stems)"))
      z <- spec[[1]]; field <- spec[[2]]; unit <- spec[[3]]
      shiny::validate(shiny::need(is.data.frame(z) && nrow(z) && field %in% names(z), "This chart is unavailable."))
      if (nzchar(input$visual_category) && "plant_category" %in% names(z))
        z <- z[which(z$plant_category == input$visual_category), , drop = FALSE]
      if (length(input$visual_species) && "species_name" %in% names(z))
        z <- z[which(z$species_name %in% input$visual_species), , drop = FALSE]
      z <- filter_group(z, input$visual_group, result()$settings$by)
      z <- z[is.finite(z[[field]]), , drop = FALSE]
      shiny::validate(shiny::need(nrow(z) > 0, "No values for this selection."))
      keys <- intersect(c(result()$settings$by, "plant_category", "species_name", "dbh_class"), names(z))
      labels <- if (length(keys)) apply(z[keys], 1, paste, collapse = " / ") else rep("Overall", nrow(z))
      idx <- group_index(z, result()$settings$by)
      g <- group_catalog()
      colors <- rep("#347b53", nrow(z))
      if (is.data.frame(g) && nrow(g) > 1L) {
        palette <- grDevices::hcl.colors(nrow(g), "Dark 3")
        colors[!is.na(idx)] <- palette[idx[!is.na(idx)]]
      }
      list(z = z, field = field, unit = unit, keys = keys, labels = labels, group_index = idx, colors = colors)
    })
    output$visual <- shiny::renderPlot({
      v <- visual_data()
      z <- v$z; field <- v$field; unit <- v$unit; keys <- v$keys; labels <- v$labels
      graphics::par(cex.axis = 1.25, cex.lab = 1.35, cex.main = 1.4, font.main = 2,
                    col.axis = "#20352b", col.lab = "#20352b", col.main = "#173f30")
      if ("dbh_class" %in% names(z)) {
        panel_keys <- setdiff(keys, "dbh_class")
        panel <- if (length(panel_keys)) apply(z[panel_keys], 1, paste, collapse = " / ") else rep("Overall", nrow(z))
        panels <- unique(panel)
        graphics::par(mfrow = c(length(panels), 1), mar = c(5, 5, 3, 1))
        for (p in panels) {
          q <- z[panel == p, , drop = FALSE]
          graphics::barplot(q[[field]], names.arg = q$dbh_class, las = 2,
            col = v$colors[panel == p], border = NA, ylim = c(0, max(1, z[[field]]) * 1.12),
            ylab = unit, main = p, cex.names = 1.1)
          graphics::mtext("DBH class (cm)", side = 1, line = 3.7, cex = 1.1)
        }
      } else {
        ord <- if (all(is.na(v$group_index))) order(z[[field]]) else order(-v$group_index, z[[field]])
        graphics::par(mar = c(5, min(24, max(9, max(nchar(labels)) * 0.46)), 4, 1))
        graphics::barplot(z[[field]][ord], names.arg = labels[ord], horiz = TRUE, las = 1,
                          col = v$colors[ord], border = NA, xlab = unit, main = input$chart, cex.names = 1.1)
      }
    }, height = function() {
      v <- visual_data()
      if ("dbh_class" %in% names(v$z)) {
        k <- setdiff(v$keys, "dbh_class")
        n <- if (length(k)) nrow(unique(v$z[k])) else 1L
        return(max(420, 360 * n))
      }
      max(440, 32 * nrow(v$z) + 120)
    })
    output$download_ui <- shiny::renderUI({
      if (!is.null(workbook())) shiny::downloadButton("download", "Download Excel results")
    })
    output$download <- shiny::downloadHandler(filename = function() "NepInventory_Module1.xlsx",
      content = function(file) { shiny::req(workbook()); if (!file.copy(workbook(), file, overwrite = TRUE)) stop("Download failed.") })
    output$template <- shiny::downloadHandler(filename = function() "NepInventory_Master_Template.xlsx",
      content = function(file) {
        path <- system.file("extdata", "NepInventory_Master_Template.xlsx", package = "NepInventory")
        if (!nzchar(path)) stop("Master template not found. Reinstall NepInventory.")
        if (!file.copy(path, file, overwrite = TRUE)) stop("Template download failed.")
      })
    session$onSessionEnded(function() { if (!is.null(workbook())) unlink(workbook()) })
  }
  app <- shiny::shinyApp(ui, server, onStart = function() {
    if (auto_stop) later::later(function() {
      if (session_generation == 0L) shiny::stopApp()
    }, delay = 120)
  })
  app
}
