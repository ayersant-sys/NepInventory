# Module 1: User guide

## What Module 1 covers

Module 1 supports the analysis of forest structure, species composition,
density, basal area, diversity and regeneration from field inventory
records.

## Installation and launch

Follow the [installation and update
instructions](https://ayersant-sys.github.io/NepInventory/#installation-and-usage)
to install the package and its GUI dependencies.

``` r

library(NepInventory)
launch_nepinventory()
```

From version 0.2.1, the GUI runs in your default browser without
blocking the R console. Close the browser tab to exit; the local server
stops shortly after the last connected tab is closed.

## Prepare one inventory sheet

Download the master Excel template from the GUI. Enter data in the first
worksheet (`Inventory`), starting in row 2, and consult its separate
`Field Guide` for requirements and examples. The data sheet is blank
apart from the headers. Use one row per measured stem or aggregated
count. Leave unused optional fields blank or remove them. Fill `count`
on every row if retained; remove the entire column only when every row
represents one individual. Use the following exact column names.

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

1.  Open Module 1: Forest Structure, Composition & Diversity.
2.  Upload CSV or Excel data (first worksheet), load one of the three
    synthetic demonstration datasets, or download the master Excel
    template.
3.  Review Data Quality & Readiness. Basic validation does not establish
    field accuracy or representativeness.
4.  For uploaded data, select grouping variables (columns beginning with
    `group_`), vegetation category and diameter class width (default 10
    cm). Demo 2 and Demo 3 automatically use `group_id` unless you
    choose to pool all groups. Group names (e.g., Control and Thinned)
    come directly from the input data.
5.  Run analysis. Inspect completed and skipped components.
6.  Use **Display group** in Results and Visual summary to view an
    individual group or all groups. Excel downloads retain all analyzed
    groups.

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

### Flexible grouping for your own inventory

The three demonstration datasets illustrate a single group, two groups
and multiple groups. They are examples only; users do not choose an
inventory type when uploading their own data. The same master Excel
template supports any number of group values. Empty optional grouping
columns are ignored.

For block-wise analysis within a community forest, use the template
column `group_block` and enter the block name for every plot record (for
example, Block A, Block B, Block C and Block D). Ensure plot identifiers
are unique within each boundary, even across blocks. Select
`group_block` in the GUI, or use:

``` r

structure_analysis(d, by = "group_block")
```

Multiple grouping columns can also be selected together, for example
`by = c("group_forest", "group_block")` when both columns exist. Each
observed combination receives a separate descriptive summary.
Group-level values do not automatically define sampling strata or
forest-area weights. Combining block results into a forest-wide
population estimate may require area weights and a suitable sampling
design.

## Interpret outputs

Composition reports observed counts and relative abundance. Density
reports stems/ha; frequency reports percentage of occupied plots. Basal
area is in m2/ha; IVI combines relative density, frequency and
dominance. Diversity includes mean plot and pooled indices, which are
not interchangeable. Diameter structure summarizes size classes.
Regeneration uses recognized seedling/sapling categories and their own
sampled areas.

The Excel workbook includes Description, Group Summary (for grouped
analyses) or Forest Summary (for ungrouped analyses), Species
Composition, Species Density, Species Basal Area, Diversity, Diameter
Structure, Species Diameter, Regeneration, Plot Level and Tree Level
sheets, subject to available results. Estimate in the summary sheet may
be a plot mean or a pooled stem statistic; consult its basis. Undefined
statistics may be blank. SD, SE and CV are descriptive, not design-based
confidence intervals.

## Understanding tree-level and plot-level statistics

The **Basis** column in the Forest Summary or Group Summary worksheet
tells you what is being averaged. For inventories with plot-based
sampling, plot-level summaries are usually the starting point for
interpreting forest conditions. Pooled-stem summaries answer a different
question about the measured trees.

| Basis | What it means | Meaning of N |
|----|----|----|
| Plots | First calculate the attribute for each plot, then average the plot values. | Number of contributing sampled plots (or valid plot indices for diversity). |
| Valid plots | First calculate DBH, QMD or height in each plot with valid measurements, then average those plot statistics. Each valid plot has equal weight. | Number of plots with a finite value for that attribute. |
| Pooled stems | Combine the measured stems within the selected group and vegetation category; each valid stem contributes according to its recorded count. | Number of stems with valid measurements for that attribute. |

### Example 1: Why can mean DBH differ?

Imagine two equal-area plots:

| Plot   | Measured stems | Mean DBH (cm) |
|--------|---------------:|--------------:|
| Plot 1 |              2 |            30 |
| Plot 2 |              8 |            10 |

**Plot-level mean DBH** gives each valid plot equal weight:

**(30 + 10) / 2 = 20 cm**

**Pooled-stem mean DBH** gives each measured stem equal weight
(accounting for the recorded stem count):

**(2 × 30 + 8 × 10) / (2 + 8) = 14 cm**

The first result describes the average plot; the second describes the
average measured tree. Neither replaces the other. The same distinction
applies to mean height. Pooled QMD is calculated from all valid squared
stem diameters, not by averaging plot QMDs; the two QMD statistics
therefore have different meanings.

### Example 2: Basal area per hectare

For basal area, first sum the basal areas of measured trees within each
plot, convert the plot total to square metres per hectare, and then
average across sampled plots. For three equal-area plots of 500 m2:

| Plot   | Total tree BA in plot (m2) | Plot BA (m2/ha) |
|--------|---------------------------:|----------------:|
| Plot 1 |                          1 |              20 |
| Plot 2 |                        1.5 |              30 |
| Plot 3 |                          2 |              40 |

Mean basal area is (20 + 30 + 40) / 3 = 30 m2/ha. Density is summarized
similarly by expanding counts to stems per hectare before averaging plot
values. These are plot-based estimates, not averages of individual tree
attributes.

### Which result should I report?

| Attribute or question | Appropriate interpretation |
|----|----|
| Density, basal area or regeneration density per hectare | Plot-based average; retain sampled empty plots as zeros where applicable. |
| Average plot DBH or height | Mean across valid plots. |
| Average measured tree DBH or height | Pooled stems. |
| QMD | Pooled QMD describes the measured stems as a whole; mean plot QMD describes the average plot QMD. |
| Diversity | Mean plot diversity describes local plot diversity; pooled diversity is recalculated from combined species counts and describes the observed assemblage. |

### Interpreting SD, SE and sample size

- **SD** describes variation among valid plot-level values.
- **SE** is the conventional SD divided by the square root of the number
  of valid plots; its interpretation relies on the sampling design and
  independence assumptions.
- **CV** expresses SD relative to the mean. It is undefined when the
  mean is zero.
- For pooled-stem DBH, QMD and height, the workbook reports the estimate
  and number of valid measured stems; SD, SE and CV are left blank in
  those summary rows.
- An explicitly sampled empty plot contributes zero to density and basal
  area. It has no defined mean DBH, QMD or height, so it does not
  contribute to those valid-plot means. Missing measurements must not be
  treated as zero.

Tree-level descriptive statistics do not make trees independent sampling
units for inferential tests. Treating all measured trees as independent
when they are clustered within plots may lead to pseudoreplication. For
inference, consider the actual sampling design, nesting and any sampling
weights. Module 1 reports descriptive results and does not provide
design-based inventory precision.

The GUI option **Pool all groups (overall analysis)** refers to
combining research groups rather than calculating pooled-stem
statistics. A grouped analysis can contain both plot-based and
pooled-stem summaries within each group.

Module 1 does not estimate biomass, carbon, harvestable stock or
regeneration adequacy. The other GUI modules remain under development.
