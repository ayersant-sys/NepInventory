# Export Module 1 inventory results

Exports supported Module 1 results as consolidated scientific tables,
with methods and references in the Description worksheet.

## Usage

``` r
export_module1(x, file = "Module1_results.xlsx", overwrite = TRUE)
```

## Arguments

- x:

  A forest_structure_analysis result or long-form inventory accepted by
  structure_analysis.

- file:

  Output Excel workbook path.

- overwrite:

  Logical; replace an existing file.

## Details

Requires the optional openxlsx package. Missing or undefined values are
blank. Numeric formatting does not round stored values. Unsupported
tables are omitted. Descriptive plot statistics are not design-based
estimates of sampling precision.

## Value

Invisibly returns the normalized workbook path.
