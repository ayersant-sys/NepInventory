# Forest frequency analysis

Calculates absolute frequency (percentage of sampled plots in which a
taxon occurs) and relative frequency for a selected taxonomic level.

## Usage

``` r
forest_frequency(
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

An object of class \`forest_frequency_result\`.
