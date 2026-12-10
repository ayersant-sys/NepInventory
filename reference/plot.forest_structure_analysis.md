# Plot a Module 1 analysis result

Draws one of the automatically prepared Module 1 figures using base R.
The exact source data used for every available figure are retained in
\`x\$figure_data\` and the plotting specification in
\`x\$figure_specs\`.

## Usage

``` r
# S3 method for class 'forest_structure_analysis'
plot(x, which = NULL, ...)
```

## Arguments

- x:

  A \`forest_structure_analysis\` object.

- which:

  Name of the figure to draw. If omitted, the first available figure is
  used.

- ...:

  Additional arguments passed to \`barplot()\`.

## Value

Invisibly returns the figure specification used.
