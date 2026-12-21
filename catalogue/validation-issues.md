# Catalogue and validation notes

## Invalid HEX value
- `blush_quartz`: supplied as `#E8DICC`. This is invalid because `I` is not a hexadecimal digit. It is excluded from palettes pending confirmation; no replacement is inferred.

## Duplicate names with different values
- `dusty_rose` occurs as `#D0A19D` and `#DCAE96`. Both are retained as separate records with IDs `dusty_rose_1` and `dusty_rose_2`.

## Exact duplicate values
- `lavanda_cinza` and `Beige_mist` both use `#9896BB`. Both names are retained.

## Naming notes
- `fog_brown` is retained as supplied with `#5D6DA5`, despite the blue appearance of the value.
- `shadow_olive` (`#344979`) is close to, but distinct from, `azul_tinta` (`#34487A`).
- `lilás` is retained as the display name; the normalised identifier is `lilas`.

## Validation required
Before claiming accessibility, document protanopia, deuteranopia and tritanopia simulations, grayscale/lightness assessment, qualitative pairwise distinguishability, contrast checks and evaluation at intended output size. Photosensitivity is separate: avoid flashing and rapid alternation; muted static colours do not establish photosensitivity safety.
