# Reproducible ggplot2 examples for Ethereal Science palettes.
# Run from the repository root with: Rscript examples/ggplot2/ethereal_examples.R
# Plotted values are synthetic and demonstrate palette application only.

required <- c("jsonlite", "ggplot2")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))

root <- normalizePath(".", mustWork = TRUE)
read_palette <- function(path) {
  x <- jsonlite::fromJSON(file.path(root, path))
  if (is.null(x$colors) || !length(x$colors)) stop("No colours in ", path)
  x
}

out <- file.path(root, "examples", "ggplot2", "output")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# 1. Qualitative scatter plot: colour is supplemented by point shape.
qual <- read_palette("palettes/qualitative/glacier.json")
set.seed(42)
qual_df <- do.call(rbind, lapply(seq_along(qual$colors), function(i) {
  data.frame(
    x = rnorm(35, mean = (i - 1) * 1.15, sd = 0.34),
    y = rnorm(35, mean = sin((i - 1) * 0.8), sd = 0.48),
    group = paste("Group", i)
  )
}))
p1 <- ggplot2::ggplot(qual_df, ggplot2::aes(x, y, colour = group, shape = group)) +
  ggplot2::geom_point(size = 2.5, alpha = 0.9) +
  ggplot2::scale_colour_manual(values = qual$colors) +
  ggplot2::scale_shape_manual(values = c(16, 15, 17, 18, 8)) +
  ggplot2::labs(title = paste(qual$name, "— qualitative example"),
                subtitle = "Synthetic data; colour is paired with shape",
                x = "Illustrative dimension 1", y = "Illustrative dimension 2") +
  ggplot2::theme_classic()
ggplot2::ggsave(file.path(out, "qualitative_scatter.png"), p1, width = 7.2, height = 4.8, dpi = 300)

# 2. Sequential heatmap.
seq <- read_palette("palettes/sequential/glacier.json")
heat <- expand.grid(sample = factor(seq_len(12)), feature = factor(seq_len(18)))
heat$value <- with(heat, as.numeric(sample) * as.numeric(feature))
p2 <- ggplot2::ggplot(heat, ggplot2::aes(feature, sample, fill = value)) +
  ggplot2::geom_tile() +
  ggplot2::scale_fill_gradientn(colours = seq$colors) +
  ggplot2::labs(title = "Glacier — sequential example", subtitle = "Synthetic values",
                x = "Feature", y = "Sample", fill = "Scaled value") +
  ggplot2::theme_minimal()
ggplot2::ggsave(file.path(out, "sequential_heatmap.png"), p2, width = 7.2, height = 4.4, dpi = 300)

# 3. Divergent bar plot with zero as the midpoint.
div <- read_palette("palettes/divergent/blue-rose.json")
values <- c(-2.4, -1.6, -0.8, -0.25, 0.2, 0.7, 1.1, 1.8, 2.3)
breaks <- seq(-2.5, 2.5, length.out = length(div$colors) + 1)
idx <- pmax(1, pmin(length(div$colors), findInterval(values, breaks, rightmost.closed = TRUE)))
div_df <- data.frame(feature = factor(paste("Feature", seq_along(values)),
                                      levels = rev(paste("Feature", seq_along(values)))),
                     value = values, colour = div$colors[idx])
p3 <- ggplot2::ggplot(div_df, ggplot2::aes(value, feature, fill = colour)) +
  ggplot2::geom_col(colour = "#333333", linewidth = 0.25) +
  ggplot2::scale_fill_identity() +
  ggplot2::geom_vline(xintercept = 0, linewidth = 0.4) +
  ggplot2::labs(title = "Blue–Rose — divergent example", subtitle = "Synthetic effects around zero",
                x = "Illustrative effect", y = NULL) +
  ggplot2::theme_classic()
ggplot2::ggsave(file.path(out, "divergent_bar.png"), p3, width = 7.2, height = 4.4, dpi = 300)

message("Examples saved to ", out)
