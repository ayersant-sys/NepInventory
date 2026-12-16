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

The following symbols are used throughout the equations. Species and
taxon are used interchangeably here. All calculations refer to the
selected vegetation category and analysis group.

| Symbol | Meaning | Unit |
|:---|:---|:---|
| i | Species or taxon index | — |
| j | Plot index | — |
| r | Inventory record index | — |
| n | Number of sampled plots, including explicitly recorded empty plots | plots |
| A_j | Sampled area of plot j for the relevant vegetation category | m² |
| c_r | Stem count represented by record r | stems |
| d_r | Diameter at breast height (DBH) recorded for record r | cm |
| h_r | Height recorded for record r | m |
| N\_{ij} | Observed number of stems of taxon i in plot j | stems |
| N_j | Total number of stems in plot j | stems |

The total number of stems in a plot is N_j=\sum_i N\_{ij}. The summation
symbol \sum means to add the relevant observations together. One hectare
equals 10,000 m².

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

**Abundance (observed number of stems)**

N_i = \sum\_{j=1}^{n} N\_{ij}

**Relative abundance (%)**

RA_i = \frac{N_i}{\sum_k N_k}\times 100

Here N_i is the total number of observed stems of species i across all
sampled plots, and \sum_k N_k is the total across all species.

Abundance is the observed stem count, not a per-hectare estimate. RA is
the percentage of observed stems represented by a taxon within the group
and vegetation category. Area is not required. Taxonomic composition
alone cannot establish population abundance.

### 3.2 Density

Function:
[`forest_density()`](https://ayersant-sys.github.io/NepInventory/reference/forest_density.md).

**Species density in a plot (stems/ha)**

D\_{ij} = \frac{N\_{ij}}{A_j}\times 10{,}000

**Total density in a plot (stems/ha)**

D_j = \sum_i D\_{ij}

**Mean species density and mean total density (stems/ha)**

\bar{D}\_i = \frac{\sum\_{j=1}^{n} D\_{ij}}{n}

\bar{D} = \frac{\sum\_{j=1}^{n} D_j}{n}

**Relative density (%)**

RD_i = \frac{\bar{D}\_i}{\sum_k \bar{D}\_k}\times 100

The factor 10,000 converts counts per square metre to counts per
hectare. For example, 5 stems recorded in a 500 m² plot correspond to
5/500\times 10{,}000=100 stems/ha.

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

**Frequency (%)**

F_i = \frac{\sum\_{j=1}^{n} I(N\_{ij}\>0)}{n}\times 100

The indicator I(N\_{ij}\>0) is 1 when species i occurs in plot j and 0
when it is absent. Thus, the numerator is the number of plots containing
that species.

**Relative frequency (%)**

RF_i = \frac{F_i}{\sum_k F_k}\times 100

For example, a species found in 3 of 5 sampled plots has a frequency of
60%.

Frequency is plot occupancy, not the proportion of stems. Absolute
frequencies can sum to more than 100%; relative frequencies sum to 100%
when defined. Frequency depends on plot size and spatial distribution
and should be compared only with compatible sampling support. See Kent
(2012) and Curtis and McIntosh (1950).

## 4. Basal area and importance value

### 4.1 Basal area

Function:
[`forest_basal_area()`](https://ayersant-sys.github.io/NepInventory/reference/forest_basal_area.md).

**Individual stem basal area (m²)**

g_r = \frac{\pi d_r^2}{40{,}000}

DBH is measured in centimetres. The denominator converts the circular
cross-sectional area to square metres. A record representing c_r stems
contributes c_r g_r m².

**Plot basal area (m²/ha)**

G_j = \frac{10{,}000}{A_j}\sum\_{r\in j} c_r g_r

Here r\in j means the sum includes records belonging to plot j.

**Species basal area and mean species basal area (m²/ha)**

G\_{ij} = \frac{10{,}000}{A_j}\sum\_{r\in(i,j)} c_r g_r

\bar{G}\_i = \frac{\sum\_{j=1}^{n} G\_{ij}}{n}

The species-specific sum includes only records of species i in plot j.

**Relative dominance (%)**

RDo_i = \frac{\bar{G}\_i}{\sum_k \bar{G}\_k}\times 100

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

IVI_i = RD_i + RF_i + RDo_i

where RD_i is relative density, RF_i is relative frequency and RDo_i is
relative dominance (all expressed as percentages).

The index ranges from 0 to 300, and complete taxon values sum to 300
within a group and category. It is undefined when any component is
unavailable. The importance-value framework follows Curtis and McIntosh
(1951); NepInventory uses fixed-plot occupancy and basal-area dominance.
IVI is a composite structural descriptor, not a direct measure of
conservation value, ecological function or regeneration success.

## 5. Diversity

Function:
[`forest_diversity()`](https://ayersant-sys.github.io/NepInventory/reference/forest_diversity.md).

For either an individual plot or a pooled group, let N_i be the observed
count of species i at that aggregation level. Its proportional abundance
is:

p_i = \frac{N_i}{\sum_k N_k}

Only species with positive counts are included in the diversity sums.

### 5.1 Species richness

S = \sum_i I(N_i\>0)

Richness is the number of distinct species observed.

### 5.2 Shannon diversity index

H' = -\sum\_{i=1}^{S} p_i\ln(p_i)

Here \ln denotes the natural logarithm (Shannon, 1948). Shannon
diversity accounts for both species richness and proportional abundance.

### 5.3 Gini–Simpson diversity index

1-D = 1-\sum\_{i=1}^{S}p_i^2

The index measures the complement of observed-proportion concentration
(Simpson, 1949; Hurlbert, 1971), not the finite-sample unbiased
estimator.

### 5.4 Pielou’s evenness

J' = \frac{H'}{\ln(S)},\qquad S\>1

Evenness describes how evenly individuals are distributed among the
observed species (Pielou, 1966).

For nonempty samples, Shannon ranges from zero to \ln(S); Gini–Simpson
ranges from zero to 1-1/S; evenness ranges from zero to one when
defined. Richness is sensitive to sampling effort. Diversity comparisons
also depend on sampling support, detectability and taxonomic
consistency.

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

**Arithmetic mean DBH (cm)**

\bar{d} = \frac{\sum_r c_r d_r}{\sum_r c_r}

**Quadratic mean diameter (QMD, cm)**

QMD = \sqrt{\frac{\sum_r c_r d_r^2}{\sum_r c_r}}

Both diameter equations use records with valid DBH. QMD is the diameter
corresponding to the mean individual basal area, and gives greater
weight to larger diameters than the arithmetic mean. The median DBH is
calculated from replicated measurements using integer stem counts.

**Arithmetic mean height (m)**

\bar{h} = \frac{\sum_r c_r h_r}{\sum_r c_r}

The height equation uses records with valid height. Minimum and maximum
height describe observed measured stems.

Pooled stem statistics weight plots implicitly by measured stem count.
Mean plot statistics weight each valid plot equally. They are distinct
estimands; the mean of plot QMDs is not pooled QMD. Empty plots have
undefined DBH and height statistics. Missing measurements are excluded
from the corresponding pooled means, so selective measurement can bias
interpretation.

For worked examples and guidance on selecting and interpreting a
reporting basis, see [Understanding tree-level and plot-level
statistics](https://ayersant-sys.github.io/NepInventory/articles/module1-user-guide.html#understanding-tree-level-and-plot-level-statistics)
in the user guide.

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

Seedling and sapling densities are calculated independently using their
respective sampled areas.

D\_{\mathrm{seedling},j} =
\frac{N\_{\mathrm{seedling},j}}{A\_{\mathrm{seedling},j}}\times 10{,}000

D\_{\mathrm{sapling},j} =
\frac{N\_{\mathrm{sapling},j}}{A\_{\mathrm{sapling},j}}\times 10{,}000

Here N denotes the observed count and A the actual sampled area (m²) for
the corresponding vegetation category and plot. Mean densities across
plots use the same averaging procedure as in Section 3.2. Default
recognized labels include seedling(s), sapling(s), regeneration, regen
and seedling/sapling variants, matched without case sensitivity. In the
standalone regeneration function, explicit category selection overrides
these defaults; the master runner instead restricts regeneration to
recognized labels within the selected categories. Selecting a
mature-tree category explicitly can therefore produce a density summary
under this function. Users must supply ecologically appropriate
categories. No universal DBH threshold, regeneration adequacy
classification or recruitment rate is inferred from a single inventory.

## 8. Descriptive statistics

Let x_j be a valid plot-level observation (e.g., plot density, basal
area or Shannon diversity) and n_v the number of valid observations.

**Arithmetic mean**

\bar{x}=\frac{\sum\_{j=1}^{n_v}x_j}{n_v}

**Sample standard deviation (SD)**

SD=\sqrt{\frac{\sum\_{j=1}^{n_v}(x_j-\bar{x})^2}{n_v-1}}

**Standard error (SE)**

SE=\frac{SD}{\sqrt{n_v}}

**Coefficient of variation (CV, %)**

CV=\frac{SD}{\lvert\bar{x}\rvert}\times 100

SD describes variation among sampled plots, SE describes the
conventional precision of the mean, and CV expresses variability
relative to the absolute mean.

Mean, SD and SE retain the units of the original metric; CV is expressed
as a percentage.

SD and SE require at least two valid observations. CV additionally
requires a nonzero mean. Undefined values are represented as NA in R and
blank cells in Excel. The conventional SE assumes independent
observations for its usual interpretation; spatial dependence, unequal
selection probabilities and stratified designs require appropriate
variance estimators. Module 1 does not report design-based confidence
intervals or relative sampling error. See Cochran (1977).

## 9. Worked example

Three equal 500 m² tree plots contain the following stems:

| Plot | Taxon | DBH (cm) |
|------|-------|---------:|
| P1   | A     |       20 |
| P1   | B     |       30 |
| P2   | A     |       40 |
| P2   | A     |       20 |
| P3   | A     |       30 |
| P3   | B     |       50 |

### 9.1 Density, abundance and frequency

Each plot contains two stems, so its density is:

D_j = \frac{2}{500}\times 10{,}000 = 40\\ \mathrm{stems/ha}

Across all three plots, species A has four stems and B has two.

RA_A = \frac{4}{6}\times 100 = 66.67\\

F_A = \frac{3}{3}\times 100 = 100\\

| Metric                     | Species A | Species B |
|:---------------------------|----------:|----------:|
| Observed abundance (stems) |         4 |         2 |
| Relative abundance (%)     |     66.67 |     33.33 |
| Mean density (stems/ha)    |     26.67 |     13.33 |
| Relative density (%)       |     66.67 |     33.33 |
| Frequency (%)              |    100.00 |     66.67 |
| Relative frequency (%)     |     60.00 |     40.00 |

### 9.2 Basal area and stand structure

For plot P1, the two trees have DBH of 20 and 30 cm.

G_1 = \frac{10{,}000}{500} \left(\frac{\pi(20^2+30^2)}{40{,}000}\right)
= 2.0420\\ \mathrm{m^2/ha}

The three plot basal areas are 2.0420, 3.1416 and 5.3407 m²/ha. Their
mean is 3.5081 m²/ha.

\bar{d}=\frac{20+30+40+20+30+50}{6} =31.6667\\ \mathrm{cm}

QMD=\sqrt{\frac{6{,}700}{6}} =33.4166\\ \mathrm{cm}

### 9.3 Pooled diversity and mean plot diversity

The pooled proportions are p_A=4/6=2/3 and p_B=2/6=1/3.

H'=-\left\[\frac{2}{3}\ln\left(\frac{2}{3}\right)
+\frac{1}{3}\ln\left(\frac{1}{3}\right)\right\] =0.6365

1-D=1-\left\[\left(\frac{2}{3}\right)^2+
\left(\frac{1}{3}\right)^2\right\] =0.4444

J'=\frac{0.636514\ldots}{\ln(2)}=0.9183

Plots P1 and P3 each have two equally abundant species, whereas P2 has
only one species. Thus, the mean plot Shannon index is:

\overline{H'}=\frac{\ln(2)+0+\ln(2)}{3}=0.4621

This illustrates why the pooled index (0.6365) and the arithmetic mean
of the plot indices (0.4621) are different.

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
