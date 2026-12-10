# Forest diversity analysis

Calculates plot-level taxon richness, Shannon diversity, Simpson
diversity (1 - sum p^2), and Pielou evenness, with optional grouped
summaries.

## Usage

``` r
forest_diversity(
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

An object of class \`forest_diversity_result\`.
