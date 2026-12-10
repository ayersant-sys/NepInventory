# Export NepInventory analysis to Excel

Creates a predictable multi-sheet Excel workbook from a Module 1
analysis. The workbook retains result tables, figure-source data,
deterministic results text, skipped-analysis reasons, and available
figures. Sheets remain present when an analysis is unsupported and
explain why the output was not generated.

## Usage

``` r
export_inventory_analysis(
  x,
  file = "NepInventory_results.xlsx",
  overwrite = TRUE,
  by = NULL,
  plant_category = NULL,
  include_figures = TRUE
)
```

## Arguments

- x:

  A `forest_structure_analysis` object or a long-form NepInventory
  dataset accepted by
  [`structure_analysis()`](https://ayersant-sys.github.io/NepInventory/reference/structure_analysis.md).

- file:

  Output `.xlsx` file path.

- overwrite:

  Logical; overwrite an existing file? Default `TRUE`.

- by:

  Optional grouping columns used only when `x` is raw data.

- plant_category:

  Optional plant-category filter used only when `x` is raw data.

- include_figures:

  Logical; include available Module 1 figures in corresponding workbook
  sheets. Default `TRUE`.

## Value

Invisibly returns the normalized output file path.

## Examples

``` r
if (FALSE) { # \dontrun{
res <- structure_analysis(my_inventory)
export_inventory_analysis(res, "NepInventory_results.xlsx")
} # }
```
