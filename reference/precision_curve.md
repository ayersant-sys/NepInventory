# Build a precision-versus-sample-size curve

Build a precision-versus-sample-size curve

## Usage

``` r
precision_curve(x, variable, n_min = 5L, n_max = NULL)
```

## Arguments

- x:

  A \`forest_adequacy\` object.

- variable:

  One variable name assessed in \`x\`.

- n_min:

  Minimum sample size shown, default 5.

- n_max:

  Maximum sample size. If NULL, chosen automatically.

## Value

A data.frame with sample size and expected relative error percent.
