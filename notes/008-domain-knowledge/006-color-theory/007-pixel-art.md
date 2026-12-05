# Pixel Art

## HSB

Pixel-art tools work in HSB (also called HSV): hue 0--360°, saturation 0--100%, brightness 0--100%. It is not perceptual, so judge the result by eye. See [Color Dimensions](001-color-dimensions.md).

## Color Ramps

A ramp is a run of colors ordered by brightness. It is the unit a pixel-art palette is built from, and each step is a shading level for one material.

::: {.table-responsive}

| Channel    | Across the ramp, dark → light                                                 |
| ---------- | ----------------------------------------------------------------------------- |
| Brightness | Rises steadily. Starts above 0 unless black is wanted; smaller steps near 100 |
| Saturation | Peaks in the middle; never 0 or 100. Larger steps at the ends                 |
| Hue        | Shifts steadily (*hue shifting*)                                              |

:::

Never combine maximum saturation with maximum brightness: the result is eye-burning.

## Hue Shifting

Rotate hue as brightness changes instead of changing brightness alone. A positive shift warms highlights and cools shadows, which reads as natural light. Ramps without it ("straight ramps") look flat and clash with ramps of other hues. Shifts up to about 20° per step work.

## Building a Palette

1.  Pick the middle swatch of the first ramp: the most vivid color you'll allow.
2.  Set swatch count and hue shift, e.g. 9 swatches at +20° each.
3.  Tune saturation and brightness per swatch for even contrast between neighbors.
4.  Duplicate the ramp and rotate its hue to make more. 8 ramps at 45° apart cover the wheel.
5.  Add desaturated copies of the middle swatches as natural neutrals.
6.  Export as `.png` for Aseprite, `.aco` or `.ase` for Adobe tools.

Because ramps share the hue shift, neighbors across ramps also harmonize. Diagonal moves through the palette work as well as moves along one ramp. Use few colors per image; pull a small subset from the big palette. [Lospec](https://lospec.com/palette-list) collects ready-made palettes.

## Dithering

Dithering fakes an in-between color with a pattern of two palette colors when the palette lacks it.

**Ordered dithering** compares each pixel against a tiled threshold map. The standard map is the Bayer matrix:

::: {.term}

```{#cb1 .text .number-lines}
M2 = 1/4 × | 0 2 |
           | 3 1 |
```

:::

Larger power-of-two maps (`M4`, `M8`) build recursively from `M2`. A 4×4 map gives 17 distinct patterns between two colors. It is regular and tiles cleanly, which suits pixel art and gradients on low-color displays.

---

[Last modified: 2026-12-04]{.note-modified}
