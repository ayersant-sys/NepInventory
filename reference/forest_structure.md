# Forest stand-structure analysis

Summarizes DBH and height, calculates quadratic mean diameter (QMD), and
creates a DBH-class table when DBH is available.

## Usage

``` r
forest_structure(
  data,
  by = NULL,
  plant_category = NULL,
  dbh_breaks = NULL,
  dbh_width = 10
)
```

## Arguments

- data:

  A long-form NepInventory dataset or file path.

- by:

  Optional grouping columns.

- plant_category:

  Optional plant-category filter.

- dbh_breaks:

  Optional numeric DBH class boundaries. When omitted, classes are
  generated from zero using `dbh_width`.

- dbh_width:

  Positive class width in cm (default 10), used when `dbh_breaks` is
  omitted.

## Value

An object of class \`forest_structure_result\`.
