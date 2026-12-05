# Contrast and Accessibility

## WCAG 2.2 Thresholds

::: {.table-responsive}

| Criterion                 | Level | Applies to                                          | Minimum                        |
| ------------------------- | ----- | --------------------------------------------------- | ------------------------------ |
| 1.4.3 Contrast (Minimum)  | AA    | Body text and images of text                        | 4.5:1                          |
| 1.4.3                     | AA    | Large text: ≥ 18 pt, or ≥ 14 pt bold                | 3:1                            |
| 1.4.6 Contrast (Enhanced) | AAA   | Body text / large text                              | 7:1 / 4.5:1                    |
| 1.4.11 Non-text Contrast  | AA    | UI component boundaries, states, icons, chart marks | 3:1 against adjacent colors    |
| 1.4.1 Use of Color        | A     | Any information                                     | Color is never the only signal |

:::

Thresholds are hard: `4.499:1` fails `4.5:1`. Do not round. Logos and incidental text (a sign in a photo) are exempt. Brand guidelines are not.

## The Formula

::: {.term}

```{#cb1 .text .number-lines}
ratio = (L1 + 0.05) / (L2 + 0.05)    L1 = lighter relative luminance, L2 = darker; 0–1
```

:::

The range is 1:1 (same color) to 21:1 (black on white). Hue and chroma do not enter; only luminance does.

## APCA, for Dark Mode

WCAG 2's ratio overstates contrast for dark colors: a 4.5:1 pair near black can be functionally unreadable, so it is not a guide for dark mode. APCA, the candidate method for WCAG 3, reports lightness contrast `Lc` from 0 to about 105 and is perceptually uniform: the same `Lc` reads the same at any lightness.

::: {.table-responsive}

| `Lc` | Minimum for                                                              |
| ---- | ------------------------------------------------------------------------ |
| 90   | Preferred for body text                                                  |
| 75   | Body text, at least 18 px / weight 400                                   |
| 60   | Other content text, at least 24 px / 400 or 16 px / 700                  |
| 45   | Headlines (≥ 36 px / 400 or 24 px / 700); fine icons                     |
| 30   | Placeholder and disabled text; solid icons                               |
| 15   | Dividers and other non-semantic elements. Below this, treat as invisible |

:::

Add 15 to each for an AAA-like target. Check pairs at [apcacontrast.com](https://apcacontrast.com).

## Color Vision Deficiency

About 8% of men have red--green deficiency: deutan about 6%, protan about 2%. Blue--yellow (tritan) is under 0.01%. Most affected people still see color, but red and green collapse toward the same hue.

Allowed:

* Pair color with a second cue: icon, label, underline, pattern, position.
* Separate status colors by lightness as well as hue.
* Test with a CVD simulator and in grayscale.

Not Allowed:

* Red vs green as the only error/success signal.
* Links distinguished from body text by color alone.
* Chart series told apart by hue alone. See [Data Visualization](006-data-visualization.md).

---

[Last modified: 2026-12-04]{.note-modified}
