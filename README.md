# Ethereal Science

**Ethereal Science** is a curated collection of soft, dusty, misty and vintage-inspired colour palettes for scientific data visualisation.

The project brings together an aesthetic visual identity and a careful approach to data communication. It is designed for use in figures from fields such as molecular biology, oncology, transcriptomics, microbiome research and ecology.

> **Accessibility note:** these palettes are experimental design resources, not a certification of accessibility. No palette is universally safe for every form of colour-vision deficiency, display, print process or viewing condition. Each palette must be evaluated in the context of its intended use.

## Palette families

Palettes are organised by the role they play in data visualisation:

- **Qualitative** — distinguish categories without implying an order.
- **Sequential** — represent an ordered progression, such as low to high abundance or expression.
- **Divergent** — emphasise deviation around a meaningful midpoint, such as a fold-change baseline or zero.

The initial collection includes five visual families: Glacier, Orchid, Sage, Earth and Winter.

## Colour accessibility and responsible use

Colour choice is only one part of accessible scientific visualisation.

- Test figures under protanopia, deuteranopia and tritanopia simulations.
- Inspect figures in grayscale, especially when the data depend on ordered lightness.
- Check foreground/background contrast for labels, axes and annotations.
- Use redundant encodings where possible: combine colour with shape, line type, symbols, direct labels or patterns.
- Do not communicate a critical distinction through colour alone.
- Avoid flashing, strobing and rapid colour alternation. Muted colours do not, by themselves, make an animated visualisation safe for photosensitive viewers.
- Evaluate the final exported figure at its intended size and on more than one display where practical.

Colour-vision deficiency and photosensitivity are different accessibility considerations. This repository addresses them as separate design concerns; it does not claim that a static colour palette can prevent photosensitive reactions.

## Repository structure

```text
palettes/
  qualitative/
  sequential/
  divergent/
catalogue/
  colours.json
  validation-issues.md
accessibility/
  colorblind-simulations/
  grayscale/
  contrast/
examples/
  ggplot2/
  matplotlib/
```

Palette files use JSON and HEX colour values. The catalogue preserves the supplied colour inventory, including similar colours and aliases, so that later curation does not erase the original source material.

## Current validation status

The first palette drafts are **candidate palettes**. They have not yet been quantitatively certified for perceptual uniformity, colour-vision-deficiency robustness, grayscale performance or contrast. In particular:

- Sequential palettes require a verified monotonic lightness progression.
- Divergent palettes require a clearly defined midpoint and balanced visual emphasis.
- Qualitative palettes require pairwise distinguishability testing in the context of the intended number of categories.

Do not describe a palette as “colourblind-safe” until it has been tested and the test method and limitations are documented.

## Use

The JSON files can be used as source data in R, Python or other plotting workflows. Code examples and tested export workflows will be added as they are validated.

## Licence

This repository is released under the MIT License. See [LICENSE](LICENSE).

## Contributions

Suggestions for palette refinements, accessibility tests, additional scientific plotting examples and documentation are welcome. Please preserve original colour records when proposing catalogue changes, and document any renaming or correction explicitly.
