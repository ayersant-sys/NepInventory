# Forest regeneration analysis

Summarizes regeneration density by plant category and taxon. Categories
are taken exactly as recorded; guideline-based regeneration status
belongs to the Nepal Operational Plan module rather than this general
ecological function.

## Usage

``` r
forest_regeneration(
  data,
  by = NULL,
  taxon = "species_name",
  plant_category = NULL
)
```

## Arguments

- data:

  A data.frame or CSV/Excel file path using the NepInventory long-form
  input convention.

- by:

  Optional character vector of grouping columns.

- taxon:

  Taxonomic column used for the breakdown. One of \`species_name\`,
  \`genus\`, or \`family\` when available.

- plant_category:

  Optional plant-category filter.

## Value

An object of class \`forest_regeneration_result\`.
