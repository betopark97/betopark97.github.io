# Color Dimensions

## Three Numbers per Color

Human eyes have three kinds of cone cells, so every color space describes a color with three numbers. The design-friendly spaces all split those numbers the same way:

::: {.table-responsive}

| Dimension               | Range               | Question it answers                    |
| ----------------------- | ------------------- | -------------------------------------- |
| Hue                     | angle, 0--360°      | Which color: red, yellow, green, blue? |
| Lightness (value, tone) | black ↔ white       | How light or dark does it look?        |
| Chroma (saturation)     | gray ↔ most vivid   | How much color is in it?               |

:::

Names differ per space: HSL says *saturation* and *lightness*, OKLCH says *chroma* and *lightness*, Material's HCT says *chroma* and *tone*, pixel-art tools say HSB *saturation* and *brightness*. See [Color Models](002-color-models.md).

## Perceived Lightness Is the One That Matters

Contrast, readability and grayscale legibility depend on lightness alone, not hue or chroma. A UI that still works in grayscale has good contrast.

Only a **perceptual** space keeps lightness honest across hues. In HSL, `hsl(60 100% 50%)` (yellow) and `hsl(240 100% 50%)` (blue) share `L = 50%` yet look far apart in brightness. In OKLCH or HCT, equal lightness looks equally light.

## Chroma Has a Ceiling per Hue

Each hue reaches a different maximum chroma at each lightness, limited by the screen's gamut and by human vision. Bright yellow exists; bright dark yellow does not. Perceptual spaces show this as holes in the picker. HSL hides it by stretching every hue to `100%`. Asking for a chroma above the ceiling gets gamut-mapped. See [Color Models](002-color-models.md#gamut).

---

[Last modified: 2026-12-04]{.note-modified}
