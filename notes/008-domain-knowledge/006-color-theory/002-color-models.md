# Color Models

## Formats Compared

::: {.table-responsive}

| Format                  | Example                   | Perceptual? | Wide gamut (P3)? | Use for                                 |
| ----------------------- | ------------------------- | ----------- | ---------------- | --------------------------------------- |
| Hex / `rgb()`           | `#ca0000`, `rgb(202 0 0)` | No          | No               | Interchange; what tools export          |
| `hsl()`                 | `hsl(210 60% 64%)`        | No          | No               | Nothing new. Lightness lies across hues |
| `color(display-p3 …)`   | `color(display-p3 1 0 0)` | No          | Yes              | Rarely; unreadable like RGB             |
| `oklch()`               | `oklch(0.45 0.26 264)`    | Yes         | Yes, and beyond  | Authoring palettes and tokens           |

:::

## What I Do

Allowed:

* Author design tokens in `oklch()`. Lightness is perceptual, so a ramp of equal `L` steps looks even and hue swaps keep contrast.

* Derive variants with relative color syntax:

  ::: {.term}

  ```{#cb1 .css .number-lines}
  :root { --base: orange; }
  .lighter { background: oklch(from var(--base) calc(l + 0.15) c h); }
  .darker  { background: oklch(from var(--base) calc(l - 0.15) c h); }
  ```

  :::

* Check chosen colors in a gamut-aware picker such as [oklch.com](https://oklch.com/).

Not Allowed:

* Lightening or darkening with HSL math (or Sass `darken()`): `+10%` gives different results for blue and purple.
* Swapping hue in HSL to make a semantic color (brand → error red); the lightness shifts and text can become unreadable.

## `oklch()` Syntax

::: {.term}

```{#cb2 .css .number-lines}
oklch(L C H)
oklch(L C H / A)

oklch(0 0 0)           /* black */
oklch(1 0 0)           /* white; any hue at L = 1 is white */
oklch(0.8 0.12 100)    /* yellow */
oklch(0.8 0.12 225)    /* blue at the same perceived lightness */
oklch(0.8 0.12 100 / 50%)
```

:::

::: {.table-responsive}

| Channel | Range                      | Note                                                                                             |
| ------- | -------------------------- | ------------------------------------------------------------------------------------------------ |
| `L`     | `0`--`1` (or `0%`--`100%`) | Perceived lightness. `%` does not work in `calc()` or relative colors                            |
| `C`     | `0` up                     | Gray at `0`. Stays below `0.37` for sRGB and P3                                                  |
| `H`     | `0`--`360`                 | Red ≈ 20, yellow ≈ 90, green ≈ 140, blue ≈ 220, purple ≈ 320. Angles differ from HSL's           |
| `A`     | `0`--`1`                   | Optional alpha after `/`                                                                         |

:::

OKLCH is the polar form of Oklab (Björn Ottosson, 2020). Prefer it over CIE `lch()`, whose blues (hue 270--330) drift toward purple when lightness or chroma changes.

## Gamut

* **sRGB** is the standard screen gamut, about 35% of visible colors.
* **Display P3** adds about 30% more, mostly saturated greens and reds. All modern Apple devices and many OLED screens support it.
* Hex, `rgb()` and `hsl()` cannot express P3 colors. `oklch()` can.

Out-of-gamut colors are *gamut-mapped*. Clipping RGB channels is fast but shifts hue. Reducing OKLCH chroma keeps hue, and CSS Color 4 requires it, but browsers have shipped clipping. Ship an sRGB value and a P3 override:

::: {.term}

```{#cb3 .css .number-lines}
.accent { background: oklch(0.6973 0.155 112.79); }
@media (color-gamut: p3) {
  .accent { background: oklch(0.6973 0.176 112.79); }
}
```

:::

`stylelint-gamut` flags P3 colors missing the `@media` wrapper.

---

[Last modified: 2026-12-04]{.note-modified}
