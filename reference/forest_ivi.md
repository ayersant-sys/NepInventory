# Forest importance value index analysis

Combines relative density, relative frequency, and relative dominance
into the conventional tree-layer importance value index (IVI; maximum
300).

## Usage

``` r
forest_ivi(data, by = NULL, taxon = "species_name", plant_category = NULL)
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

An object of class \`forest_ivi_result\`.
