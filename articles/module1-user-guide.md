# Module 1: User guide

## What Module 1 covers

Module 1 supports the analysis of forest structure, species composition,
density, basal area, diversity and regeneration from field inventory
records.

![Module 1 conceptual infographic showing forest structure, density,
basal area, species composition, diversity and
regeneration](https://ayersant-sys.github.io/NepInventory/reference/figures/module1-forest-structure.webp)

*AI-generated conceptual illustration of Module 1 analytical components.
Example plot dimensions and charts do not represent observed inventory
results or a prescribed sampling design.*

## Installation and launch

``` r

# Install from GitHub
remotes::install_github("ayersant-sys/NepInventory")
library(NepInventory)
launch_nepinventory()
```

Install optional GUI and spreadsheet dependencies with
`install.packages(c("shiny", "bslib", "DT", "readxl", "openxlsx"))`.

## Prepare one inventory sheet

Use one row per measured stem or aggregated count. Use the following
exact column names.

| Column | Meaning |
|----|----|
| plot_id | Required plot identifier |
| species_name | Species name or consistent code, required for positive counts |
| count | Nonnegative integer; defaults to one if column omitted |
| plant_category | Tree, Seedling, Sapling or other consistent layer label |
| sample_plot_size_m2 | Actual sampled area in square metres |
| dbh_cm | Diameter at breast height in centimetres |
| height_m | Height in metres |
| boundary_id | Optional forest or block identifier |
| boundary_area_ha | Optional boundary area in hectares |
| group\_\* | Optional plot-level research grouping |
| tree_id | Optional unique stem identifier within plot |
| family, genus | Optional taxonomic fields |
| elevation_m, x, y, epsg | Optional location metadata |
| tree_quality | Optional quality classification |

Example:

| plot_id | species_name     | plant_category | count | sample_plot_size_m2 | dbh_cm |
|---------|------------------|----------------|------:|--------------------:|-------:|
| P1      | Shorea robusta   | Tree           |     1 |                 500 |     25 |
| P1      | Schima wallichii | Tree           |     1 |                 500 |     18 |
| P2      | Shorea robusta   | Tree           |     1 |                 500 |     30 |
| P1      | Shorea robusta   | Seedling       |     8 |                  25 |        |
| P2      |                  | Seedling       |     0 |                  25 |        |

The final row records a sampled empty seedling plot. Do not omit empty
plots. Use the same area within each vegetation category; different
categories can have different areas. Never change actual field areas
merely to satisfy validation.

## GUI workflow

1.  Open Module 1: Structure, Composition & Diversity.
2.  Upload CSV or Excel data (first worksheet), or download the example
    template.
3.  Review Data Quality & Readiness. Basic validation does not establish
    field accuracy or representativeness.
4.  Select grouping variables, vegetation category and diameter class
    width (default 10 cm).
5.  Run analysis. Inspect completed and skipped components.
6.  Explore visual summaries and download Excel tables.

## R workflow

``` r

d <- data.frame(plot_id = c("P1","P1","P2"),
                species_name = c("Sal","Schima","Sal"),
                plant_category = "Tree",
                count = 1, sample_plot_size_m2 = 500,
                dbh_cm = c(25,18,30))
r <- structure_analysis(d)
r$skipped
r$analyses$density$result
export_module1(r, "Module1_results.xlsx")
```

For grouped analysis, supply a complete plot-level grouping column, for
example `structure_analysis(d, by = "group_forest_type")` when that
column exists.

## Interpret outputs

Composition reports observed counts and relative abundance. Density
reports stems/ha; frequency reports percentage of occupied plots. Basal
area is in m2/ha; IVI combines relative density, frequency and
dominance. Diversity includes mean plot and pooled indices, which are
not interchangeable. Diameter structure summarizes size classes.
Regeneration uses recognized seedling/sapling categories and their own
sampled areas.

The Excel workbook includes Description, Forest Summary, Species
Composition, Species Density, Species Basal Area, Diversity, Diameter
Structure, Species Diameter, Regeneration, Plot Level and Tree Level
sheets, subject to available results. Estimate in Forest Summary may be
a plot mean or a pooled stem statistic; consult its basis. Undefined
statistics may be blank. SD, SE and CV are descriptive, not design-based
confidence intervals.

Module 1 does not estimate biomass, carbon, harvestable stock or
regeneration adequacy. The other GUI modules remain under development.
