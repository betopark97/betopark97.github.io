# Harmony

## Schemes by Hue Angle

A color scheme is a set of hues at fixed angles on the color wheel. Pick a base hue, then add the others by rotation.

::: {.table-responsive}

| Scheme              | Hues (offset from base)              | Character                               |
| ------------------- | ------------------------------------ | --------------------------------------- |
| Monochromatic       | 0° only; vary lightness and chroma   | Calm, cohesive. Safest for UI           |
| Analogous           | neighbors, e.g. −30°, 0°, +30°       | Low tension; one hue dominates          |
| Complementary       | 0°, 180°                             | Maximum contrast between hues           |
| Split-complementary | 0°, 150°, 210°                       | Complementary contrast, less tension    |
| Triadic             | 0°, 120°, 240°                       | Balanced and rich                       |
| Tetradic            | two complementary pairs              | Hard to balance; let one color dominate |

:::

Rotate hue in a perceptual space such as `oklch()`, keeping `L` and `C` fixed. In HSL the rotated colors change lightness. See [Color Models](002-color-models.md).

## Neutrals

Near-neutrals (low chroma at any hue: grays, beiges, browns) take on the hue complementary to an adjacent saturated color. A gray next to bright red looks slightly green. Material's neutral palettes carry a little of the source hue for this reason. See [UI Palettes](005-ui-palettes.md).

## In an Interface

* Most surface area is neutral. Saturated color goes where attention should go: primary action, selection, status.
* Hue difference does not make text readable; lightness difference does. See [Contrast and Accessibility](004-contrast-and-accessibility.md).
* Material 3 starts from one source color and derives the other key colors by fixed hue and chroma shifts. See [UI Palettes](005-ui-palettes.md).

---

[Last modified: 2026-12-04]{.note-modified}
