# Forest basal area and dominance analysis

Calculates basal area from DBH and summarizes basal area per hectare
overall and by taxon. Relative dominance is based on taxon basal area
per hectare.

## Usage

``` r
forest_basal_area(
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

An object of class \`forest_basal_area_result\`.
