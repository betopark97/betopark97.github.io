# UI Palettes

Material 3's dynamic color is the reference model here. Its algorithm is open source in [Material Color Utilities](https://github.com/material-foundation/material-color-utilities).

## Tonal Palettes

A tonal palette holds one hue and chroma at every lightness ("tone") from 0 (black) to 100 (white). Material's HCT space uses CAM16 for hue and chroma and CIELAB `L*` for tone, so tone is perceptual.

::: {.table-responsive}

| Step               | Material 3                                                                                                     |
| ------------------ | -------------------------------------------------------------------------------------------------------------- |
| 1\. Source color   | One color, picked or extracted from an image (e.g. wallpaper)                                                  |
| 2\. Key colors     | Source plus derived hue/chroma shifts: primary, secondary, tertiary, neutral, neutral variant (error is fixed) |
| 3\. Tonal palettes | One per key color, tones 0--100                                                                                |
| 4\. Scheme         | Each color role takes one tone from one palette; light and dark schemes take different tones                   |

:::

Tone difference sets contrast:

::: {.table-responsive}

| Tone difference | Guarantees WCAG ratio          |
| --------------- | ------------------------------ |
| ≥ 40            | ≥ 3:1 (non-text, large text)   |
| ≥ 50            | ≥ 4.5:1 (body text)            |

:::

So I pick tones, not hex values, and the contrast follows. Example: `primary = 207H 80C 90T`, `onPrimary = 207H 80C 40T`, 50 apart.

## Semantic Tokens

Code references roles, never raw colors. A role is the "number" in paint-by-number; the scheme decides its value.

::: {.term}

```{#cb1 .css .number-lines}
:root {
  --color-primary:    oklch(0.55 0.15 250);
  --color-on-primary: oklch(0.98 0.01 250);
  --color-surface:    oklch(0.99 0.005 250);
  --color-on-surface: oklch(0.25 0.01 250);
  --color-error:      oklch(0.55 0.2 25);
}
.button { background: var(--color-primary); color: var(--color-on-primary); }
```

:::

* Every background role has an `on-` role for content placed on it. Each pair is chosen to meet contrast.
* Containers (`primary-container` / `on-primary-container`) give a softer tint of the same role.
* Neutral palettes carry a little of the source hue, so grays match the brand.

## Dark Mode

Dark mode is a second scheme from the same tonal palettes, not an inversion of hex values.

Allowed:

* Swap tones per role: dark surfaces, light `on-` colors.
* Check dark-mode pairs with APCA. WCAG 2 overstates dark-color contrast. See [Contrast and Accessibility](004-contrast-and-accessibility.md#apca-for-dark-mode).

Not Allowed:

* `filter: invert()` or flipping lightness per hex value.
* Reusing light-mode accent colors on dark surfaces unchanged.

## Contrast Levels

Material ships default, medium and high contrast schemes. Default guarantees 4.5:1 for text and icons and 3:1 for required non-text elements, and aims for 7:1 on high-emphasis text.

---

[Last modified: 2026-12-04]{.note-modified}
