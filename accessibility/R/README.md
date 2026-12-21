# R palette diagnostics

Install the required packages once:

```r
install.packages(c("jsonlite", "colorspace", "farver"))
```

Then, from the repository root:

```bash
Rscript accessibility/R/test_palettes.R
```

The script analyses all JSON palettes and writes a CSV plus swatch sheets to `accessibility/reports/`.
