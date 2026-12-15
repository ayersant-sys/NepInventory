# Plot Module 1 results in R

Draw a basic bar chart from the results of
[`structure_analysis()`](https://ayersant-sys.github.io/NepInventory/reference/structure_analysis.md).
This is an optional R-based alternative to the graphical interface; it
uses previously calculated values and does not rerun the analysis.

## Usage

``` r
# S3 method for class 'forest_structure_analysis'
plot(x, which = NULL, ...)
```

## Arguments

- x:

  A `forest_structure_analysis` object returned by
  [`structure_analysis()`](https://ayersant-sys.github.io/NepInventory/reference/structure_analysis.md).

- which:

  A single character string identifying the figure to draw. Defaults to
  `NULL`, which selects the first available figure. See Details for the
  supported names.

- ...:

  Additional graphical arguments passed to
  [`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html), such
  as `col` or `cex.names`.

## Value

Invisibly returns the list containing the selected figure specification.

## Details

The available figure names depend on the input data and completed
analysis components. Use `names(x$figure_specs)` to inspect them before
plotting.

- `"composition"`:

  Relative species or taxon abundance (%).

- `"density"`:

  Mean density (stems/ha).

- `"frequency"`:

  Plot occupancy frequency (%).

- `"basal_area"`:

  Mean basal area (m2/ha).

- `"ivi"`:

  Importance Value Index (0–300).

- `"dbh_structure"`:

  Observed stem counts by DBH class, when available.

Not all figures are available for every dataset. If the requested figure
is unavailable, select one of the names returned by
`names(x$figure_specs)`. If this is empty, inspect `x$skipped` and the
input data for missing measurements or unsupported analyses.

The method uses
[`graphics::barplot()`](https://rdrr.io/r/graphics/barplot.html) and
draws one basic bar chart at a time. It does not currently provide
dedicated diversity or regeneration charts or automatically separate
groups into panels. For grouped inventories, use the GUI visualizations
or the underlying result tables when group-specific interpretation is
required. The exact plot-source data and figure specifications are
retained in `x$figure_data` and `x$figure_specs`.

## Examples

``` r
if (FALSE) { # \dontrun{
# Example inventory: three measured stems across two plots
d <- data.frame(
  plot_id = c("P1", "P1", "P2"),
  species_name = c("Sal", "Schima", "Sal"),
  plant_category = "Tree",
  count = 1,
  sample_plot_size_m2 = 500,
  dbh_cm = c(25, 18, 30)
)

res <- structure_analysis(d)

# Inspect the figures that can be drawn
names(res$figure_specs)

# Draw the first available figure
plot(res)

# Draw a particular figure and customize its appearance
if (is.element("density", names(res$figure_specs))) {
  plot(res, which = "density", col = "forestgreen", cex.names = 0.8)
}

if (is.element("basal_area", names(res$figure_specs))) {
  plot(res, which = "basal_area")
}
} # }
```
