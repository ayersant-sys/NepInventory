# Launch the NepInventory graphical interface

Launch the NepInventory graphical interface

## Usage

``` r
launch_nepinventory(launch.browser = TRUE)
```

## Arguments

- launch.browser:

  Open the application in a browser. If FALSE, run in the foreground
  without opening a browser.

## Value

Invisibly, the background process when launched in a browser, or the
Shiny application result in foreground mode.

## Details

The default launch keeps the R console available. Closing the last
connected browser tab stops the local server after a short delay.
