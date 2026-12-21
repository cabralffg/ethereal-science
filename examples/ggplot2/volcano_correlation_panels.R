# Volcano plot and correlation matrix with Ethereal Science palettes.
# Run from the repository root with:
#   Rscript examples/ggplot2/volcano_correlation_panels.R
# Plotted values are synthetic and demonstrate palette application only.

suppressPackageStartupMessages(library(ggplot2))
library(grid)
source("R/ethereal.R")

out <- file.path("examples", "ggplot2", "output")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
set.seed(2026)

# --- Volcano -----------------------------------------------------------------
# Colour is supplemented by point shape: this palette is low in chroma and
# colour alone does not separate the groups under protanopia.
n <- 3000
lfc  <- rnorm(n, 0, 1.15)
padj <- 10^(-rgamma(n, 1.5, 1.0))
LFC_C <- 0.75; P_C <- 1e-3
dir <- ifelse(lfc >  LFC_C & padj < P_C, "Up",
       ifelse(lfc < -LFC_C & padj < P_C, "Down", "NS"))
d <- data.frame(lfc, y = -log10(padj), direcao = factor(dir, levels = c("Down", "NS", "Up")))

g1 <- ggplot(d, aes(lfc, y, colour = direcao, fill = direcao, shape = direcao)) +
 geom_vline(xintercept = c(-LFC_C, LFC_C), linetype = 2, linewidth = .3, colour = "#B9B4C2") +
 geom_hline(yintercept = -log10(P_C),      linetype = 2, linewidth = .3, colour = "#B9B4C2") +
 geom_point(size = 1.15, alpha = .8, stroke = .15) +
 scale_colour_manual(values = c(Down = COR_DOWN, NS = COR_NS, Up = COR_UP), name = NULL) +
 scale_fill_manual  (values = c(Down = COR_DOWN, NS = COR_NS, Up = COR_UP), name = NULL) +
 scale_shape_manual (values = c(Down = FORMA_DOWN, NS = FORMA_NS, Up = FORMA_UP), name = NULL) +
 labs(title = "Volcano plot", subtitle = "Differential expression \u2014 synthetic data",
      x = expression(log[2] ~ fold ~ change), y = expression(-log[10] * (p[adj]))) +
 tema_lab(base_size = 9) +
 theme(legend.position = c(.5, .97), legend.direction = "horizontal")

# --- Correlation matrix ------------------------------------------------------
# Lower triangle including the diagonal: 5 variables give 15 cells, and the
# labels line up with the rows and columns they name.
genes <- paste("Gene", LETTERS[1:5])
X <- matrix(rnorm(300), ncol = 5)
X[, 2] <- X[, 2] + 0.9 * X[, 1]
X[, 4] <- X[, 4] - 0.7 * X[, 3]
M <- cor(X); dimnames(M) <- list(genes, genes)

ij <- which(lower.tri(M, diag = TRUE), arr.ind = TRUE)
cm <- data.frame(linha  = factor(genes[ij[, 1]], levels = rev(genes)),
                 coluna = factor(genes[ij[, 2]], levels = genes),
                 r      = M[lower.tri(M, diag = TRUE)])

rampa <- pal_div(101, familia = "blue-rose")
clar <- function(h) {
 v <- col2rgb(h) / 255
 s <- ifelse(v <= .04045, v / 12.92, ((v + .055) / 1.055)^2.4)
 as.numeric(c(.2126, .7152, .0722) %*% s)
}
cm$txt <- ifelse(sapply(rampa[round((cm$r + 1) / 2 * 100) + 1], clar) < .35, "white", "#393B47")

g2 <- ggplot(cm, aes(coluna, linha, fill = r)) +
 geom_tile(colour = "white", linewidth = .9) +
 geom_text(aes(label = sprintf("%.2f", r), colour = txt), size = 2.5, show.legend = FALSE) +
 scale_colour_identity() +
 scale_fill_gradientn(colours = rampa, limits = c(-1, 1),
                      breaks = c(-1, -.5, 0, .5, 1), name = "r") +
 coord_equal() +
 labs(title = "Correlation matrix", subtitle = "Variable relationships \u2014 synthetic data",
      x = NULL, y = NULL) +
 tema_lab(base_size = 9) +
 theme(panel.grid = element_blank(), legend.position = "right",
       axis.text.x = element_text(angle = 30, hjust = 1))

png(file.path(out, "volcano_correlation_panels.png"),
    width = 7.4, height = 3.5, units = "in", res = 400)
grid.newpage()
pushViewport(viewport(layout = grid.layout(1, 2, widths = unit(c(1, 1.05), "null"))))
print(g1, vp = viewport(layout.pos.row = 1, layout.pos.col = 1))
print(g2, vp = viewport(layout.pos.row = 1, layout.pos.col = 2))
invisible(dev.off())
message("Written: ", file.path(out, "volcano_correlation_panels.png"))
