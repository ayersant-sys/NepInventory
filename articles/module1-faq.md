# Module 1: FAQ and troubleshooting

## Input errors

| Message or symptom | Cause and resolution |
|----|----|
| Missing required column plot_id | Use the exact column name plot_id. |
| plot_id cannot be missing or blank | Identify every sampled plot. |
| Missing species_name | Supply a consistent species name or code for each positive-count record. |
| count must contain non-negative integers | Remove fractional, negative or missing counts; verify against field records. |
| contains invalid numeric values | Remove units or text from numeric cells; use numeric values and genuine missing cells. |
| must be positive when supplied | Check area, DBH and height units; leave unmeasured values missing rather than zero. |
| tree_id must be unique within each plot | Correct duplicate identifiers; omit the whole column if automatic IDs are appropriate. |
| must be constant within each plot | Reconcile conflicting plot metadata or group labels against field records. |
| must be constant within each boundary | Check boundary area values. |
| Grouping column(s) not found | Select an existing column. |
| contains missing or blank values | Complete the selected grouping column. |
| No records matched the requested plant_category | Check spelling and case of category labels. |
| Density requires sampled area for every selected record | Supply actual support areas, including empty plots. |
| Sample plot area must be constant across plots within each vegetation category | Use a compatible equal-area dataset; do not falsify field areas. |
| Missing DBH | Check positive-count records in the measured layer. |
| No default regeneration categories were recognized | Use appropriate seedling/sapling labels, or explicitly select categories in the standalone regeneration function. |

## What is the master template?

The master Excel workbook has a blank `Inventory` worksheet (headers
only) and a separate `Field Guide`. Enter actual field records in the
first worksheet. Keep its exact core column names. Unused optional
fields may be left blank or removed. Enter a nonnegative integer in
`count` on every record if the column is retained; remove it only when
each row represents one individual. The three demonstration files are
separate from this template.

## Can I analyze more than three groups or separate forest blocks?

Yes. The three demonstrations are examples, not an inventory-type
restriction. Use the same master input format for your own data. Add a
complete plot-level column such as `group_block` and select it under
Grouping variables to analyze each block separately. More than three
group values are supported, and multiple `group_` columns can be
selected together. See [Flexible grouping for your own
inventory](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html#flexible-grouping-for-your-own-inventory).

## Why was an analysis skipped?

The master runner attempts supported components and reports reasons for
skipping others. Missing area prevents area-standardized density;
missing DBH prevents basal area and complete IVI. Inspect `r$skipped` or
the GUI results. Preliminary readiness is not a guarantee that every
component will run.

## Why are some values blank?

SD and SE need at least two valid observations. CV is undefined at zero
mean. Evenness is undefined for fewer than two taxa. Empty plots have
undefined mean diameter and height. Missing results are not necessarily
zeros.

## Why are there Pooled stems and Valid plots rows in the Excel summary?

Pooled stems describes the measured trees, while Valid plots describes
the average of individual plot statistics. For example, if one plot has
two trees averaging 30 cm DBH and another has eight averaging 10 cm, the
pooled-stem mean is 14 cm and the mean of the two plot means is 20 cm.
Both are correct for their respective objectives.

For forest density and basal area per hectare, the plot is the sampling
unit. The N column in a plot-based summary counts contributing plots; in
a pooled-stem summary it counts measured stems with valid values. SD, SE
and CV in the summary are supplied for plot-based estimates, not the
pooled-stem rows. See the [worked examples in the user
guide](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html#understanding-tree-level-and-plot-level-statistics).

## Why do pooled and mean plot diversity differ?

Pooled indices use combined observed counts. Mean plot indices average
individual plot values. They answer different questions.

## Can I compare unequal plot sizes?

Module 1 area-standardized analyses require equal support within a
vegetation category. Nested tree, sapling and seedling plots may have
different areas. Frequency and richness also depend on sampled support.

## GUI or export problems

Follow the [installation and update
instructions](https://ayersant-sys.github.io/NepInventory/#installation-and-usage)
to install missing optional dependencies. Close the GUI browser tab and
wait a few seconds before relaunching; restart R if necessary. If using
the development repository, pull updates and reinstall the package
before testing the background GUI. Close an existing Excel output before
overwriting it. Check write permissions and available disk space. Some
external spreadsheet readers have previously reported drawing
relationship errors for exported workbooks that opened in Excel;
cross-reader compatibility is not yet established.

## Does passing validation mean the inventory is reliable?

No. Validation checks data structure and analytical requirements, not
species identification, measurement accuracy or sampling
representativeness. Module 1 does not certify statistical inventory
adequacy.

This guide covers common explicit input errors and interpretation
issues, not every possible operating-system or dependency failure.
