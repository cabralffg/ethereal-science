# Palette diagnostics for Ethereal Science.
# Run from the repository root: Rscript accessibility/R/test_palettes.R
# These are screening diagnostics, not an accessibility certification.

required <- c("jsonlite", "colorspace", "farver")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install required packages: ", paste(missing, collapse = ", "))

root <- normalizePath(".", mustWork = TRUE)
palette_files <- list.files(file.path(root, "palettes"), pattern = "\\.json$",
                            recursive = TRUE, full.names = TRUE)
out <- file.path(root, "accessibility", "reports")
dir.create(out, recursive = TRUE, showWarnings = FALSE)

relative_luminance <- function(hex) {
  rgb <- t(grDevices::col2rgb(hex)) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  as.numeric(lin %*% c(0.2126, 0.7152, 0.0722))
}
delta_e76_matrix <- function(hex) {
  lab <- farver::decode_colour(hex, to = "lab")
  if (nrow(lab) < 2) return(numeric())
  d <- as.matrix(stats::dist(lab))
  d[upper.tri(d)]
}
contrast_ratio <- function(a, b) {
  hi <- pmax(a, b); lo <- pmin(a, b)
  (hi + 0.05) / (lo + 0.05)
}
monotonic <- function(x) {
  d <- diff(x)
  all(d >= -1e-8) || all(d <= 1e-8)
}
simulate_cvd <- function(hex, type) {
  fun <- switch(type, protan = colorspace::protan,
                deutan = colorspace::deutan, tritan = colorspace::tritan)
  as.character(fun(hex, severity = 1))
}

rows <- lapply(palette_files, function(path) {
  p <- jsonlite::fromJSON(path)
  hex <- p$colors
  lum <- relative_luminance(hex)
  delta <- delta_e76_matrix(hex)
  dark_lum <- relative_luminance("#2D3A47")
  result <- data.frame(
    palette = p$name,
    type = p$type,
    n_colours = length(hex),
    min_pairwise_deltaE76 = if (length(delta)) round(min(delta), 2) else NA_real_,
    median_pairwise_deltaE76 = if (length(delta)) round(stats::median(delta), 2) else NA_real_,
    luminance_monotonic = monotonic(lum),
    luminance_range = round(diff(range(lum)), 4),
    min_contrast_white = round(min(contrast_ratio(lum, 1)), 2),
    min_contrast_dark = round(min(contrast_ratio(lum, dark_lum)), 2),
    divergent_midpoint_luminance_balance = NA_real_,
    stringsAsFactors = FALSE
  )
  if (identical(p$type, "divergent")) {
    mid <- if (is.null(p$midpoint_index)) ceiling(length(lum) / 2) else p$midpoint_index + 1
    left_arm <- rev(lum[seq_len(mid - 1)])
    right_arm <- lum[(mid + 1):length(lum)]
    n <- min(length(left_arm), length(right_arm))
    if (n > 0) {
      result$divergent_midpoint_luminance_balance <-
        round(mean(abs(left_arm[seq_len(n)] - right_arm[seq_len(n)])), 4)
    }
  }
  for (type in c("protan", "deutan", "tritan")) {
    simulated <- simulate_cvd(hex, type)
    ds <- delta_e76_matrix(simulated)
    result[[paste0("min_deltaE76_", type)]] <- if (length(ds)) round(min(ds), 2) else NA_real_
    result[[paste0("simulated_hex_", type)]] <- paste(simulated, collapse = ";")
  }
  result
})
report <- do.call(rbind, rows)
utils::write.csv(report, file.path(out, "palette_diagnostics_R.csv"), row.names = FALSE)

# Swatch sheets for original colours and CVD simulations.
for (path in palette_files) {
  p <- jsonlite::fromJSON(path)
  png(file.path(out, paste0(tools::file_path_sans_ext(basename(path)), "_R_swatches.png")),
      width = 1200, height = 620, res = 150)
  old <- par(mfrow = c(4, 1), mar = c(3, 5, 2, 1))
  on.exit(par(old), add = TRUE)
  variants <- list(original = p$colors,
                   protan = simulate_cvd(p$colors, "protan"),
                   deutan = simulate_cvd(p$colors, "deutan"),
                   tritan = simulate_cvd(p$colors, "tritan"))
  for (nm in names(variants)) {
    cols <- variants[[nm]]
    plot(seq_along(cols), rep(1, length(cols)), pch = 15, cex = 5,
         col = cols, xaxt = "n", yaxt = "n", xlab = "", ylab = "",
         main = paste(p$name, nm))
    axis(1, at = seq_along(cols), labels = cols, las = 2, cex.axis = 0.65)
  }
  dev.off()
}
message("Analysed ", nrow(report), " palettes. Report: ", file.path(out, "palette_diagnostics_R.csv"))
