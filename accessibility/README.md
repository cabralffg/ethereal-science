# Accessibility testing workflow

Run the Python and R diagnostics from the repository root. Each implementation writes a CSV summary and swatch sheets under `accessibility/reports/`.

## What is measured

- **CIELAB ΔE76 pairwise distances:** a simple colour-separation screen. It is not a perceptual pass/fail standard and does not replace ΔE2000 or task-based evaluation.
- **Relative luminance:** used to inspect grayscale structure and sequential ordering.
- **Contrast ratios:** reported against white and a dark reference. These are diagnostics for swatches; they do not automatically establish WCAG conformance for plotted marks.
- **CVD simulations:** protan, deutan and tritan simulations at full severity. They are approximations, not representations of every viewer's experience.

## Interpret by palette type

- Qualitative: inspect the smallest pairwise ΔE, including under each CVD simulation. Also inspect the actual chart at its intended size.
- Sequential: check that luminance changes monotonically in the intended direction. A monotonic result alone does not guarantee perceptual uniformity.
- Divergent: inspect both arms around the declared midpoint. Compare their luminance and perceptual progression; a midpoint balance statistic is descriptive, not a pass criterion.

## Limitations

The current scripts are screening tools. They do not assess colour adaptation, display calibration, print gamut, transparency, background interactions, thin lines, small symbols, simultaneous contrast or individual variation. No universal threshold is used to label palettes accessible. Always supplement these diagnostics with grayscale review, simulated-view review, labels/shapes/patterns as redundant encodings, and feedback from people with relevant lived experience.

Photosensitivity is a separate topic. These scripts assess static colour figures; they cannot certify animated content as safe. Avoid flashing, strobing and rapid alternation in any animation.
