# Forest taxonomic composition analysis

Summarizes observed abundance and relative abundance for a selected
taxonomic level. This analysis does not require plot area and therefore
can run when only plot identifiers, taxa and counts are available.

## Usage

``` r
forest_composition(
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

An object of class \`forest_composition_result\` containing the
composition table, plot-level abundance data, figure data,
interpretation, and settings.
