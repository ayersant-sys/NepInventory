# Forest stand-structure analysis

Summarizes DBH and height, calculates quadratic mean diameter (QMD), and
creates a DBH-class table when DBH is available.

## Usage

``` r
forest_structure(data, by = NULL, plant_category = NULL, dbh_breaks = NULL)
```

## Arguments

- data:

  A long-form NepInventory dataset or file path.

- by:

  Optional grouping columns.

- plant_category:

  Optional plant-category filter.

- dbh_breaks:

  Optional numeric DBH class boundaries. When omitted, approximately
  5-cm classes are generated from the observed range.

## Value

An object of class \`forest_structure_result\`.
