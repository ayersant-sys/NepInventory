# NepInventory <img src="https://raw.githubusercontent.com/ayersant-sys/NepInventory/main/inst/www/logo.png" align="right" width="170" alt="NepInventory logo" />

**NepInventory** is an extensible R package developed to simplify, standardize and improve the reproducibility of forest inventory analysis, with particular attention to Nepal's forestry context.

## Motivation behind NepInventory

> “As a forestry student and later as a researcher, I often found myself overwhelmed by the different sources, formulas, guidelines and calculation procedures involved in forest inventory analysis. I always felt the need for a common platform where these methods and calculations could be brought together, not only to simplify the analysis but also to help users understand what they are calculating and why.”
>
> — **Santosh Ayer**, Developer, NepInventory

NepInventory aims to make forest inventory analysis more accessible, scientifically transparent and reproducible for students, researchers and forestry professionals.

## From field measurements to forest management information

<div class="ni-workflow">
<div><strong>01</strong><br>Field inventory</div><span>→</span>
<div><strong>02</strong><br>Data quality</div><span>→</span>
<div><strong>03</strong><br>Analysis</div><span>→</span>
<div><strong>04</strong><br>Results &amp; reporting</div>
</div>

## Our guiding principles

<div class="ni-grid ni-principles">
<div><strong>Accessibility</strong><p>R and a graphical interface for different levels of programming experience.</p></div>
<div><strong>Scientific transparency</strong><p>Explicit equations, assumptions, references and limitations.</p></div>
<div><strong>Reproducibility</strong><p>Consistent workflows from raw measurements to final results.</p></div>
</div>

## Forest inventory and resource assessment

![Conceptual illustration of forest structure, density, basal area, species composition, diversity and regeneration in NepInventory Module 1](https://raw.githubusercontent.com/ayersant-sys/NepInventory/main/man/figures/module1-forest-structure.webp)

*Conceptual illustration of Module 1 analytical components, generated for NepInventory using AI. The example plot size and charts do not represent observed inventory results or a prescribed sampling design.*

Module 1 provides an integrated workflow for:

- Species composition, density, frequency and importance value.
- Basal area, diameter structure and measured tree attributes.
- Species richness, Shannon diversity, Gini-Simpson diversity and Pielou evenness.
- Seedling and sapling density using category-specific sampling areas.

The same analytical functions support R, the graphical interface and Excel reporting. Missing optional inputs are reported rather than silently replaced.

## Package modules

<div class="ni-grid">
<div><small>MODULE 01 · IMPLEMENTED</small><h3>Structure, Composition &amp; Diversity</h3><p>Species composition, density, basal area, diversity and regeneration.</p><a href="https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html">Explore Module 1</a></div>
<div><small>MODULE 02 · PLANNED</small><h3>Inventory Adequacy &amp; Precision</h3><p>Sampling intensity, statistical precision and sample size assessment. Methods and workflow under development.</p></div>
<div><small>MODULE 03 · PLANNED</small><h3>Nepal Operational Plan</h3><p>Inventory summaries, growing stock, biomass and carbon for forest management planning.</p></div>
<div><small>MODULE 04 · PLANNED</small><h3>Environmental Gradients</h3><p>Relationships between forest attributes and environmental conditions.</p></div>
<div><small>MODULE 05 · PLANNED</small><h3>Statistical Analysis</h3><p>Guided statistical analysis of forest inventory data.</p></div>
</div>

Growing stock, biomass and carbon estimation within the planned operational plan module will use [nepalallometry](https://ayersant-sys.github.io/nepalallometry/) rather than duplicate its allometric equations.

## Installation

```r
install.packages("remotes")
remotes::install_github("ayersant-sys/NepInventory")
install.packages(c("shiny", "bslib", "DT", "readxl", "openxlsx"))
library(NepInventory)
launch_nepinventory()
```

## Documentation

- [Get started](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html)
- [Methods & Equations](https://ayersant-sys.github.io/NepInventory/articles/module1-scientific-methods.html)
- [Help & Troubleshooting](https://ayersant-sys.github.io/NepInventory/articles/module1-faq.html)

## Existing precision assessment

The original plot-level precision workflow remains supported through `assess_inventory()`. It evaluates sampling intensity and statistical precision separately, using SRS variance or an explicit SRS approximation for systematic inventories.

```r
result <- assess_inventory("inventory.csv")
result$summary
plot_precision_curve(result, "volume_ha")
```

This workflow requires one row per equal-area plot, unlike the long-form Module 1 input.

## Developers

Santosh Ayer and Kishor Prasad Bhatta.

## Licence

MIT.
