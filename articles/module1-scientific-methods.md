# Module 1: Scientific methods

Scientific methods and analytical framework — NepInventory, development
version 0.2.0.

## 1. Purpose and scope

Module 1 describes the sampled forest vegetation using observed
abundance, density, frequency, basal area, importance value, diversity,
diameter structure and regeneration. It does not estimate growth,
biomass, carbon, harvesting potential or design-based population
precision. The R functions, GUI and Excel reporting use the same
analytical results. The master function is
[`structure_analysis()`](https://ayersant-sys.github.io/NepInventory/reference/structure_analysis.md).

## 2. Sampling units and notation

A sampling unit is a plot within a vegetation category. Where boundary
identifiers are supplied, plot identity is the combination of boundary
and plot identifiers. Grouping variables define separate descriptive
summaries; they do not automatically define statistical strata or area
weights.

Let j index plots, i taxa and r records. Let A_j be sampled area in
square metres, c_r the number of stems represented by a record, d_r DBH
in centimetres, h_r height in metres, and n the number of sampled plots
in the relevant group and category. N_ij is the sum of counts for taxon
i in plot j; N_j is the sum over taxa. One hectare equals 10,000 square
metres.

Use equal-area plots within a vegetation category; nested categories may
have different areas. Supply the actual sampled area for every relevant
record, including empty plots. A zero-count record with plot identifier,
category and area records an explicitly sampled empty unit. A missing
plot or category record is not evidence of absence. Use consistent
taxonomic labels and nonnegative integer counts. Aggregated records with
DBH or height represent stems sharing the recorded measurement, not a
diameter or height distribution.

## 3. Composition, density and frequency

### 3.1 Abundance and relative abundance

Function:
[`forest_composition()`](https://ayersant-sys.github.io/NepInventory/reference/forest_composition.md).

N_i = sum_j N_ij; RA_i = 100 N_i / sum_i N_i.

Abundance is the observed stem count, not a per-hectare estimate. RA is
the percentage of observed stems represented by a taxon within the group
and vegetation category. Area is not required. Taxonomic composition
alone cannot establish population abundance.

### 3.2 Density

Function:
[`forest_density()`](https://ayersant-sys.github.io/NepInventory/reference/forest_density.md).

D_ij = 10,000 N_ij / A_j; D_j = sum_i D_ij.

Mean density Dbar_i = sum_j D_ij / n; Dbar = sum_j D_j / n.

RD_i = 100 Dbar_i / sum_i Dbar_i.

Units are stems/ha. Taxa absent from a sampled plot contribute zero.
Relative density is undefined when the denominator is zero. Under
complete equal-area sampling, RA and RD coincide. They need not coincide
if support differs. Density rejects missing sampled area in selected
records, including empty plots, and requires constant sampled area
across plots within each vegetation category. Supplied counts must be
complete nonnegative integers. Unequal-area or probability-weighted
population estimation is outside the intended scope.

### 3.3 Frequency

Function:
[`forest_frequency()`](https://ayersant-sys.github.io/NepInventory/reference/forest_frequency.md).

F_i = 100 sum_j I(N_ij \> 0) / n, where I is the presence indicator.

RF_i = 100 F_i / sum_i F_i.

Frequency is plot occupancy, not the proportion of stems. Absolute
frequencies can sum to more than 100%; relative frequencies sum to 100%
when defined. Frequency depends on plot size and spatial distribution
and should be compared only with compatible sampling support. See Kent
(2012) and Curtis and McIntosh (1950).

## 4. Basal area and importance value

### 4.1 Basal area

Function:
[`forest_basal_area()`](https://ayersant-sys.github.io/NepInventory/reference/forest_basal_area.md).

Individual basal area g_r = pi d_r^2 / 40,000 (m2).

Record basal area = c_r g_r. Plot basal area per hectare G_j = (10,000 /
A_j) sum_r c_r g_r. Species-specific G_ij restricts the sum to taxon i.
Mean Gbar_i = sum_j G_ij / n.

RDo_i = 100 Gbar_i / sum_i Gbar_i.

Basal area measures stem cross-sectional area at breast height, not
crown cover or timber volume. The function requires complete DBH for
positive-count records in measured layers and explicit, constant
sampling support within those layers. When no category filter is
specified, categories without measured DBH are normally excluded from
basal area. Explicit empty plots in measured categories contribute zero.
See Avery and Burkhart (2002).

### 4.2 Importance value index

Function:
[`forest_ivi()`](https://ayersant-sys.github.io/NepInventory/reference/forest_ivi.md).

IVI_i = RD_i + RF_i + RDo_i.

The index ranges from 0 to 300, and complete taxon values sum to 300
within a group and category. It is undefined when any component is
unavailable. The importance-value framework follows Curtis and McIntosh
(1951); NepInventory uses fixed-plot occupancy and basal-area dominance.
IVI is a composite structural descriptor, not a direct measure of
conservation value, ecological function or regeneration success.

## 5. Diversity

Function:
[`forest_diversity()`](https://ayersant-sys.github.io/NepInventory/reference/forest_diversity.md).

For a plot or pooled group, let S be the number of taxa with positive
counts and p_i = N_i / sum_i N_i for the relevant aggregation.

- Richness: S.
- Shannon entropy: H = -sum_i p_i ln(p_i), using natural logarithms
  (Shannon, 1948).
- Gini-Simpson diversity: 1 - sum_i p_i^2 (Simpson, 1949; Hurlbert,
  1971). This is the complement of observed-proportion concentration,
  not the finite-sample unbiased estimator.
- Pielou evenness: J = H / ln(S), defined for S \> 1 (Pielou, 1966).

For nonempty samples, Shannon ranges from zero to ln(S); Gini-Simpson
ranges from zero to 1 - 1/S; evenness ranges from zero to one. Richness
is sensitive to sampling effort. Diversity comparisons also depend on
sampling support, detectability and taxonomic consistency.

Empty plots receive richness, Shannon and Gini-Simpson equal to zero by
explicit software convention; evenness is undefined. Single-taxon plots
have zero Shannon and Gini-Simpson and undefined evenness. Mean plot
diversity is the arithmetic mean of valid plot indices. Pooled diversity
is recalculated from summed observed counts, not averaged plot indices.
Pooled richness is observed group richness, not an estimate of total
regional richness. No rarefaction or coverage standardization is
applied.

## 6. Stand structure

Function:
[`forest_structure()`](https://ayersant-sys.github.io/NepInventory/reference/forest_structure.md).

For records with valid DBH, count-weighted arithmetic mean DBH = sum_r
c_r d_r / sum_r c_r. Quadratic mean diameter QMD = sqrt(sum_r c_r d_r^2
/ sum_r c_r). QMD is the diameter corresponding to mean individual basal
area. The median DBH is calculated from replicated measurements using
rounded integer counts; use integer stem counts. Height mean = sum_r c_r
h_r / sum_r c_r over records with valid height. Minimum and maximum
height describe observed measured stems.

Pooled stem statistics weight plots implicitly by measured stem count.
Mean plot statistics weight each valid plot equally. They are distinct
estimands; the mean of plot QMDs is not pooled QMD. Empty plots have
undefined DBH and height statistics. Missing measurements are excluded
from the corresponding pooled means, so selective measurement can bias
interpretation.

Diameter classes default to 10 cm widths starting at zero. Custom breaks
can be passed to the standalone function. Intervals are lower-inclusive
and upper-exclusive except that the last includes its upper boundary.
All measured diameters must be covered. Class counts sum observed stems;
class density and BA use plot-area expansion as above. Zero-filled
plot-by-class and plot-by-species-by-class combinations retain absences.
Relative class density and BA express shares of the entire
group/category total, including in the species-by-class table; they are
not within-species percentages. When sampled area is absent, raw class
counts can be returned. With area present, class analysis invokes
basal-area validation, so incomplete DBH can cause the structure
component to be skipped.

## 7. Regeneration

Function:
[`forest_regeneration()`](https://ayersant-sys.github.io/NepInventory/reference/forest_regeneration.md).

The same density equations are applied to seedling and sapling sampling
units, using their own sampled areas. Default recognized labels include
seedling(s), sapling(s), regeneration, regen and seedling/sapling
variants, matched without case sensitivity. In the standalone
regeneration function, explicit category selection overrides these
defaults; the master runner instead restricts regeneration to recognized
labels within the selected categories. selecting a mature-tree category
explicitly can therefore produce a density summary under this function.
Users must supply ecologically appropriate categories. No universal DBH
threshold, regeneration adequacy classification or recruitment rate is
inferred from a single inventory.

## 8. Descriptive statistics

For valid plot-level observations x_j, let n_v be their number.

Mean = sum_j x_j / n_v. Sample SD = sqrt(sum_j (x_j - mean)^2 / (n_v -
1)). Conventional SE = SD / sqrt(n_v). CV (%) = 100 SD / abs(mean).

SD and SE require at least two valid observations. CV additionally
requires a nonzero mean. Undefined values are represented as NA in R and
blank cells in Excel. The conventional SE assumes independent
observations for its usual interpretation; spatial dependence, unequal
selection probabilities and stratified designs require appropriate
variance estimators. Module 1 does not report design-based confidence
intervals or relative sampling error. See Cochran (1977).

## 9. Worked example

Three equal 500 m2 tree plots contain the following stems:

| Plot | Taxon | DBH (cm) |
|------|-------|---------:|
| P1   | A     |       20 |
| P1   | B     |       30 |
| P2   | A     |       40 |
| P2   | A     |       20 |
| P3   | A     |       30 |
| P3   | B     |       50 |

All counts are one. Each plot has density 40 stems/ha. A has four stems
and B two, giving relative abundance and relative density of 66.667% and
33.333%. Frequency is 100% for A and 66.667% for B; relative frequency
is 60% and 40%.

Plot basal areas per hectare are 2.0420, 3.1416 and 5.3407 m2/ha. Mean
BA is 3.5081 m2/ha. Pooled mean DBH is 31.6667 cm and QMD is
sqrt(6700/6) = 33.4166 cm.

Pooled Shannon is -\[(2/3) ln(2/3) + (1/3) ln(1/3)\] = 0.6365. Pooled
Gini-Simpson is 4/9 = 0.4444. Pooled evenness is 0.9183. Mean plot
Shannon is 2 ln(2)/3 = 0.4621, demonstrating the difference between
pooled and plot-level diversity.

Reproduce with:

``` r

library(NepInventory)
d <- data.frame(
  plot_id = rep(c("P1", "P2", "P3"), each = 2),
  species_name = c("A", "B", "A", "A", "A", "B"),
  plant_category = "Tree",
  count = 1,
  sample_plot_size_m2 = 500,
  dbh_cm = c(20, 30, 40, 20, 30, 50)
)
r <- structure_analysis(d)
r$analyses$density$result
r$analyses$diversity$pooled
```

## 10. Verification and limitations

The repository includes a fixed simulated inventory and base R benchmark
tests in tests/module1-benchmark.R. These independently calculate
selected metrics from the fixture, including grouped summaries. Passing
tests support numerical correctness for those scenarios, not universal
validity. Data entry, taxonomic identification, representativeness,
missingness and sampling design remain user responsibilities. The master
runner skips unsupported or failed components with reasons; inspect
these before interpreting or exporting results. Selected grouping
columns must have complete nonblank labels. Supplied numeric fields
reject malformed or nonfinite values; supplied counts reject missing,
negative and fractional values. The additional
tests/module1-invalid-input.R checks input rejection and adaptive
skipping. Both test suites passed the reported local package check. The
GUI readiness checks are preliminary, not a guarantee of data quality.

## 11. References

- Avery, T. E., & Burkhart, H. E. (2002). Forest Measurements. 5th
  ed. McGraw-Hill.
- Cochran, W. G. (1977). Sampling Techniques. 3rd ed. Wiley.
- Curtis, J. T., & McIntosh, R. P. (1950). The interrelations of certain
  analytic and synthetic phytosociological characters. Ecology, 31,
  434–455.
- Curtis, J. T., & McIntosh, R. P. (1951). An upland forest continuum in
  the prairie-forest border region of Wisconsin. Ecology, 32, 476–496.
- Hurlbert, S. H. (1971). The nonconcept of species diversity: A
  critique and alternative parameters. Ecology, 52, 577–586.
- Kent, M. (2012). Vegetation Description and Data Analysis: A Practical
  Approach. 2nd ed. Wiley-Blackwell.
- Magurran, A. E. (2004). Measuring Biological Diversity. Blackwell
  Publishing.
- Pielou, E. C. (1966). The measurement of diversity in different types
  of biological collections. Journal of Theoretical Biology, 13,
  131–144.
- Shannon, C. E. (1948). A mathematical theory of communication. Bell
  System Technical Journal, 27, 379–423, 623–656.
- Simpson, E. H. (1949). Measurement of diversity. Nature, 163, 688.

Reference details are carried forward from the existing methodological
bibliography; primary-source attribution should be reviewed before
publication.
