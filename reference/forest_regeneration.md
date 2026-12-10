# Forest regeneration analysis

Summarizes regeneration density by selected plant categories and taxon.
Mature tree categories are not automatically labelled as regeneration.
When `plant_category` is omitted, common seedling/sapling labels are
recognized conservatively; other classification systems should be
supplied explicitly. Guideline-based regeneration status belongs to the
Nepal Operational Plan module rather than this general ecological
function.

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

  Taxonomic column used for the breakdown. One of `species_name`,
  `genus`, or `family` when available.

- plant_category:

  Optional regeneration-category filter. When omitted, NepInventory
  conservatively recognizes common seedling/sapling labels. Use this
  argument explicitly for local or study-specific classification
  systems.

## Value

An object of class `forest_regeneration_result`.
