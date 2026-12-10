# Forest density analysis

Calculates total and taxon-specific stem density (stems per hectare)
from long-form inventory data. Relative density is also returned for the
selected taxonomic level. Counts are standardized using
\`sample_plot_size_m2\`.

## Usage

``` r
forest_density(data, by = NULL, taxon = "species_name", plant_category = NULL)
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

An object of class \`forest_density_result\` with \`result\`,
\`plot_data\`, \`figure_data\`, \`interpretation\`, and \`settings\`.
