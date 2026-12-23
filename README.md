# NepInventory <img src="https://raw.githubusercontent.com/ayersant-sys/NepInventory/main/inst/www/logo.png" align="right" width="170" alt="NepInventory logo" />

**NepInventory** is an extensible R package developed to simplify, standardize and improve the reproducibility of forest inventory analysis, with particular attention to Nepal's forestry context.

**Current version: 0.2.2**

## Motivation behind NepInventory

> “As a forestry student, especially when I was a beginner in forest inventory analysis, I often found myself overwhelmed by the different sources, formulas, guidelines and calculation procedures. I always felt the need for a common platform where these methods and calculations could be brought together, not only to simplify the analysis but also to help users understand what they are calculating and why.”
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

Module 1 provides an integrated workflow for:

- Species composition, density, frequency and importance value.
- Basal area, diameter structure and measured tree attributes.
- Species richness, Shannon diversity, Gini-Simpson diversity and Pielou evenness.
- Seedling and sapling density using category-specific sampling areas.

The same analytical functions support R, the graphical interface and Excel reporting. Missing optional inputs are reported rather than silently replaced.

## Package modules

<div class="ni-grid">
<div><small>MODULE 01 · IMPLEMENTED</small><h3>Forest Structure, Composition &amp; Diversity</h3><p>Species composition, density, basal area, diversity, diameter structure and regeneration.</p><a href="https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html">Explore Module 1</a></div>
<div><small>MODULE 02 · PLANNED</small><h3>Community Forest Operational Planning</h3><p>Inventory summaries, growing stock, biomass and carbon estimation to support community forest operational planning in Nepal.</p></div>
<div><small>MODULE 03 · PLANNED</small><h3>Forest–Environment Relationships</h3><p>Relationships between forest structure, species composition, regeneration and environmental gradients.</p></div>
<div><small>MODULE 04 · PLANNED</small><h3>Statistical Analysis &amp; Modelling</h3><p>Guided statistical comparisons, hypothesis testing, regression and modelling of forest inventory data.</p></div>
<div><small>MODULE 05 · PLANNED</small><h3>Inventory Adequacy &amp; Sampling Precision</h3><p>Sampling intensity, inventory precision, uncertainty and sample size assessment.</p></div>
<div><small>MODULE 06 · PLANNED</small><h3>Spatial Analysis &amp; Mapping</h3><p>Study area maps, forest boundaries, sampling plot locations and spatial visualization of inventory attributes.</p></div>
</div>

Growing stock, biomass and carbon estimation within the planned Community Forest Operational Planning module will use [nepalallometry](https://ayersant-sys.github.io/nepalallometry/) rather than duplicate its allometric equations.

## Installation and usage

### For new users

Run the following commands in R to install NepInventory and all optional GUI and spreadsheet dependencies:

```r
install.packages("remotes")

remotes::install_github(
  "ayersant-sys/NepInventory",
  dependencies = TRUE,
  upgrade = "never"
)
```

### For existing users

Close the GUI and restart your R session before updating. If you do not already have the `remotes` package, install it using the command above.

```r
remotes::install_github(
  "ayersant-sys/NepInventory",
  dependencies = TRUE,
  upgrade = "never",
  force = TRUE
)
```

This also installs any missing GUI dependencies.

### Launch the graphical interface

```r
library(NepInventory)
launch_nepinventory()
```

Since version 0.2.1, the GUI opens automatically in your default web browser and runs locally in a background R process. You can continue using the R console while performing inventory analysis in the GUI.

To close the GUI, simply close its browser tab. The server shuts down shortly after the last connected tab is closed. Run `launch_nepinventory()` again whenever you need it.

### Check your installed version (optional)

```r
packageVersion("NepInventory")
```

**Note:** Installation is required only once or when updating to a newer version. In subsequent R sessions, simply load NepInventory and launch the GUI.

## Practice with demonstration datasets

Three synthetic Excel datasets are included with the package:

| Dataset | Example application |
| --- | --- |
| Demo 1 – Single group | Inventory of a single forest |
| Demo 2 – Two groups | Control and Thinned |
| Demo 3 – Multiple groups (3+ example) | Lower, Middle and Higher elevation |

In Module 1, select **Demonstration data** as the data source, choose a dataset and click **Load demo data**. Demo 2 and Demo 3 automatically analyze each group separately using the `group_id` column. The names in this column (e.g., Control and Thinned) are used directly as group labels in results and charts; replace them with the names appropriate to your own inventory. Results and Visual summary provide a **Display group** selector for viewing all groups or one group at a time. Excel exports retain all analyzed groups. To combine all plots into one overall analysis, explicitly select **Pool all groups (overall analysis)**. You can also download the selected Excel dataset to explore its structure or practice analysis in R.

The three datasets are synthetic examples, not fixed inventory types or limits on the number of groups. All uploaded inventories use the same standardized long-form input format. Add one or more columns beginning with `group_` (e.g., `group_block` for block-wise summaries within a forest), then select the grouping variable(s) in the GUI. There is no predefined limit of three groups. Download the master Excel template in the GUI to prepare your own data. Its first worksheet (`Inventory`) contains all supported core and optional fields with no sample records; the separate `Field Guide` explains each field. Leave unused optional fields blank or remove them. The demonstrations are intended for learning and testing, not scientific inference about real forests.

## Documentation

- [Get started](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html)
- [Video Tutorials](https://ayersant-sys.github.io/NepInventory/articles/video-tutorials.html)
- [Methods & Equations](https://ayersant-sys.github.io/NepInventory/articles/module1-scientific-methods.html)
- [Help & Troubleshooting](https://ayersant-sys.github.io/NepInventory/articles/module1-faq.html)

## How to cite NepInventory

If you use NepInventory in your research, please cite the version used in your analysis. For version 0.2.2:

Ayer, S., & Bhatta, K. P. (2026). *NepInventory: Tools for Forest Inventory Analysis in Nepal* (Version 0.2.2) [Computer software]. GitHub. https://github.com/ayersant-sys/NepInventory/releases/tag/v0.2.2

The version-specific Zenodo DOI will be listed here after the new release has been archived.

For all versions, use the [concept DOI](https://doi.org/10.5281/zenodo.25263663).

To obtain the citation for your installed version, run:

```r
citation("NepInventory")
```

See [Authors and Citation](https://ayersant-sys.github.io/NepInventory/authors.html) for citation details and BibTeX.

## Developers

Santosh Ayer and Kishor Prasad Bhatta.

## Licence

MIT.
