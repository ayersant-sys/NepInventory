# NepInventory ![NepInventory logo](https://raw.githubusercontent.com/ayersant-sys/NepInventory/main/inst/www/logo.png)

**NepInventory** is an extensible R package for transparent and
reproducible forest inventory analysis in Nepal. It brings field
inventory records, ecological metrics, input validation, interactive
exploration and standardized reporting into one analytical platform.

## Forest inventory and resource assessment

Module 1 provides an integrated workflow for:

- Species composition, density, frequency and importance value.
- Basal area, diameter structure and measured tree attributes.
- Species richness, Shannon diversity, Gini-Simpson diversity and Pielou
  evenness.
- Seedling and sapling density using category-specific sampling areas.

The same analytical functions support R, the graphical interface and
Excel reporting. Missing optional inputs are reported rather than
silently replaced.

## Package modules

| Module | Development status |
|----|----|
| 1\. Structure, Composition & Diversity | Implemented in development version |
| 2\. Growing Stock & Carbon | Planned |
| 3\. Inventory Adequacy & Precision | Existing R precision tools; integrated GUI planned |
| 4\. Nepal Operational Plan | Planned |
| 5\. Environmental Gradients | Planned |
| 6\. Statistical Analysis | Planned |

## Installation

``` r

install.packages("remotes")
remotes::install_github("ayersant-sys/NepInventory")
install.packages(c("shiny", "bslib", "DT", "readxl", "openxlsx"))
library(NepInventory)
launch_nepinventory()
```

## Documentation

- [Get
  started](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html)
- [Methods &
  Equations](https://ayersant-sys.github.io/NepInventory/articles/module1-scientific-methods.html)
- [Help &
  Troubleshooting](https://ayersant-sys.github.io/NepInventory/articles/module1-faq.html)

## Existing precision assessment

The original plot-level precision workflow remains supported through
[`assess_inventory()`](https://ayersant-sys.github.io/NepInventory/reference/assess_inventory.md).
It evaluates sampling intensity and statistical precision separately,
using SRS variance or an explicit SRS approximation for systematic
inventories.

``` r

result <- assess_inventory("inventory.csv")
result$summary
plot_precision_curve(result, "volume_ha")
```

This workflow requires one row per equal-area plot, unlike the long-form
Module 1 input.

## Developers

Santosh Ayer and Kishor Prasad Bhatta.

## Licence

MIT.
