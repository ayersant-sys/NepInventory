library(NepInventory)

# A real local HTTP server is exercised only on the Linux GitHub CI runner.
# Other platforms still run the browser-free server tests in gui-server.R.
if (identical(Sys.getenv("GITHUB_ACTIONS"), "true") &&
    identical(unname(Sys.info()[["sysname"]]), "Linux") &&
    all(vapply(c("shiny", "bslib", "DT", "openxlsx", "callr", "httpuv", "later"),
               requireNamespace, logical(1), quietly = TRUE))) {
  test_background <- function() {
    urls <- character()
    old <- options(browser = function(url, ...) {
      urls <<- c(urls, url)
      invisible(NULL)
    }, timeout = 15)
    state <- getFromNamespace(".nepinventory_gui", "NepInventory")
    on.exit({
      if (!is.null(state$process) && state$process$is_alive()) {
        state$process$kill()
        state$process$wait(3000)
      }
      if (!is.null(state$log)) unlink(state$log)
      options(old)
    }, add = TRUE)
    p <- launch_nepinventory()
    stopifnot(p$is_alive(), length(urls) == 1,
              grepl("^http://127\\.0\\.0\\.1:[0-9]+$", urls[1]))
    page <- readLines(urls[1], warn = FALSE)
    stopifnot(any(grepl("NepInventory", page, fixed = TRUE)))
    # The main R process remains available while the application is listening.
    stopifnot(sum(1:10) == 55, p$is_alive())
    p2 <- launch_nepinventory()
    stopifnot(p2$get_pid() == p$get_pid(), length(urls) == 2,
              identical(urls[1], urls[2]))
    # Interrupt the event loop, allowing the child to exit and write coverage.
    p$interrupt()
    p$wait(10000)
    stopifnot(!p$is_alive())
  }
  test_background()
}
