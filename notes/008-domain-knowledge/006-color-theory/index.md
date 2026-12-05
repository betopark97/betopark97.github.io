# Color Theory

Color theory as it applies to technology: specifying colors in code, building palettes for apps and design systems, meeting contrast requirements, coloring data, and building pixel-art palettes. It targets the web platform (CSS Color 4, WCAG 2.2) and Material 3 as the reference design system. Print color (CMYK), color management pipelines and fashion or personal color analysis are out of scope.

## Reading Path

::: {.table-responsive}

| Page                                                            | What it answers                                                                          |
| --------------------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| [Color Dimensions](001-color-dimensions.md)                     | What are hue, lightness and chroma, and why is perceived lightness the one that matters? |
| [Color Models](002-color-models.md)                             | Which CSS color format do I write, and what are sRGB and P3?                             |
| [Harmony](003-harmony.md)                                       | Which hues go together, and how do I pick them by angle?                                 |
| [Contrast and Accessibility](004-contrast-and-accessibility.md) | Is this text readable, and does it pass WCAG?                                            |
| [UI Palettes](005-ui-palettes.md)                               | How do I turn one brand color into a full light and dark theme?                          |
| [Data Visualization](006-data-visualization.md)                 | Which kind of color scale fits this data?                                                |
| [Pixel Art](007-pixel-art.md)                                   | How do I build a limited palette with ramps, and when do I dither?                       |

:::

Mid-task on an interface: read [Contrast and Accessibility](004-contrast-and-accessibility.md) and [UI Palettes](005-ui-palettes.md).

## Sources

Read 2026-11-16.

* W3C, [Understanding SC 1.4.3 Contrast (Minimum)](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html), [1.4.11 Non-text Contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html), [1.4.1 Use of Color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)
* Myndex, [APCA in a Nutshell](https://git.apcacontrast.com/documentation/APCA_in_a_Nutshell.html)
* MDN, [`oklch()`](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/oklch)
* Evil Martians, [OKLCH in CSS: why we moved from RGB and HSL](https://evilmartians.com/chronicles/oklch-in-css-why-quit-rgb-hsl)
* Björn Ottosson, [A perceptual color space for image processing](https://bottosson.github.io/posts/oklab/) (Oklab)
* Material Color Utilities, [concepts](https://github.com/material-foundation/material-color-utilities/tree/main/concepts): color spaces, dynamic color scheme, color terms, contrast for accessibility
* Datawrapper, [Which color scale to use when visualizing data](https://blog.datawrapper.de/which-color-scale-to-use-in-data-vis/)
* Wikipedia, [Color scheme](https://en.wikipedia.org/wiki/Color_scheme), [Color blindness](https://en.wikipedia.org/wiki/Color_blindness), [Ordered dithering](https://en.wikipedia.org/wiki/Ordered_dithering)
* Slynyrd, [Pixelblog 1: Color Palettes](https://www.slynyrd.com/blog/2018/1/10/pixelblog-1-color-palettes)
