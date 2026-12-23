# Changelog

## NepInventory 0.2.2

- Replaced the short CSV example with a blank master Excel template
  containing all supported input fields and a separate field guide;
  entirely blank optional grouping columns are ignored.

- Clarified the three demonstration datasets are illustrative, not
  restricted inventory types; uploaded inventories use one master format
  and support arbitrary groups, including forest blocks.

- Reorganized the planned module roadmap and added Spatial Analysis &
  Mapping as Module 6. Module 1 remains the implemented inventory
  workflow.

- Renamed the Excel summary worksheet to `02_Group_Summary` for grouped
  analyses; ungrouped analyses retain `02_Forest_Summary`.

- Standardized the demonstration inventories as one-, two-, and
  three-group examples, with descriptive group names stored in a generic
  `group_id` column.

- Grouped demo analyses now default to separate results by group, with
  optional pooled analysis, group-specific table and visual display
  filters, and complete Excel exports.

- Added visual summaries for diversity, mean DBH, QMD and height, with
  distinct group colors.

- Improved master Excel template compatibility and added regression,
  edge-case, GUI and export tests, with automated test coverage
  reporting.

- Added a dedicated Video Tutorials page with the Module 1 GUI
  walkthrough.

## NepInventory 0.2.1

### New features

- Added three synthetic forest inventory datasets for demonstration and
  practice.
- Added direct downloading and loading of demonstration datasets within
  the GUI.
- Enabled background GUI execution, allowing users to continue working
  in the R console.
- Added automatic browser opening and server shutdown when the GUI is
  closed.
- Added automatic port selection and duplicate server prevention.

## NepInventory 0.2.0

### Module 1: Structure, Composition & Diversity

- Added an integrated long-form inventory workflow for trees, saplings
  and seedlings, with category-specific sampling areas and optional
  grouping variables.
- Added species composition, density, frequency, basal area, importance
  value, diversity, diameter and height structure, and regeneration
  summaries.
- Added
  [`structure_analysis()`](https://ayersant-sys.github.io/NepInventory/reference/structure_analysis.md)
  for adaptive analysis, with explanations for unsupported or skipped
  components.
- Added a Shiny graphical interface via
  [`launch_nepinventory()`](https://ayersant-sys.github.io/NepInventory/reference/launch_nepinventory.md),
  with data readiness checks, visual summaries and Excel reporting.
- Added
  [`export_module1()`](https://ayersant-sys.github.io/NepInventory/reference/export_module1.md)
  for structured spreadsheet output and optional R-based plotting of
  available figures.
- Added numerical benchmark, regression, input validation and export
  tests.
- Added the documentation website, scientific equations, worked
  examples, user guide and troubleshooting resources.
- Additional modules are planned; this release focuses on Module 1.

### Existing inventory precision workflow

- Added direct input of `.csv`, `.xlsx`, and `.xls` inventory files to
  [`assess_inventory()`](https://ayersant-sys.github.io/NepInventory/reference/assess_inventory.md).
- Forest area and fixed plot area can now be supplied as constant
  `forest_area_ha` and `plot_area_m2` columns in the input file.
- Sampling design can now be supplied as a constant `design` column
  (`srs` or `systematic`) in the input file.
- When `variables = NULL`, metadata columns are excluded automatically
  and remaining numeric plot-level attributes are assessed.
- CSV input uses base R; Excel input uses the optional `readxl` package.

## NepInventory 0.1.3

- Corrected the default Nepal Community Forest sampling-intensity
  benchmark from 0.05% to 0.5%.
- Statistical precision calculations are unchanged.

## NepInventory 0.1.2

- Removed the package-defined `achieved_precision_pct` metric.
- Added explicit `MET` / `NOT MET` status for every user-selected
  relative-error target.
- Updated printed output to show guideline-based sampling intensity
  separately from attribute-specific statistical precision.
- Clarified equal-area fixed-plot scope and systematic/fishnet
  SRS-variance approximation.
- Updated README version and terminology.
- Added a base-R smoke test for the core numerical example.
