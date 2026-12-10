# Plot a precision curve

Plot a precision curve

## Usage

``` r
plot_precision_curve(
  x,
  variable,
  n_min = 5L,
  n_max = NULL,
  targets = x$precision_targets,
  show_labels = TRUE,
  ...
)
```

## Arguments

- x:

  A \`forest_adequacy\` object.

- variable:

  One variable name assessed in \`x\`.

- n_min:

  Minimum sample size shown. Default 5.

- n_max:

  Maximum sample size shown.

- targets:

  Optional relative-error target lines in percent. Defaults to the
  targets stored in \`x\`.

- show_labels:

  Logical; label target intersections and current sample size.

- ...:

  Additional graphical arguments passed to \`plot\`.

## Value

Invisibly returns the curve data.
