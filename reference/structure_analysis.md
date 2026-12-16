# Run Module 1: forest structure, composition and diversity

Runs every Module 1 analysis supported by the supplied one-sheet
inventory. Missing optional inputs skip only the dependent analysis. Any
component-level error is captured as a skipped-analysis reason so the
overall module remains adaptive rather than failing as a whole.

## Usage

``` r
structure_analysis(data, by = NULL, plant_category = NULL, dbh_width = 10)
```

## Arguments

- data:

  A long-form NepInventory dataset or CSV/Excel file path.

- by:

  Optional character vector of grouping columns.

- plant_category:

  Optional plant-category filter.

- dbh_width:

  Positive diameter class width in cm.

## Value

An object of class \`forest_structure_analysis\`.

## Details

In addition to the component analysis objects, the returned object
contains consolidated tables, exact figure-source data, plotting
specifications, and deterministic written results. These outputs are
designed to feed future Excel and GUI layers without recalculating the
underlying forest metrics.
