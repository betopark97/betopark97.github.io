# Data Visualization

## Pick the Scale by the Data

Color encodes whatever position does not. A choropleth already places regions, so color carries the value. A line chart already plots the value, so color tells the lines apart.

::: {.table-responsive}

| Data                     | Scale       | Shape                                       | Example                                      |
| ------------------------ | ----------- | ------------------------------------------- | -------------------------------------------- |
| Unordered categories     | Categorical | Distinct hues                               | Countries, products, industries              |
| Low → high               | Sequential  | Light → dark, one or more hues              | Revenue, temperature, age                    |
| Below / above a midpoint | Diverging   | Two sequential ramps sharing a light center | Change vs last year, election margin, Likert |
| One thing that matters   | Highlight   | Accent hue on gray                          | "Our product" vs competitors                 |

:::

Sequential and diverging scales are *quantitative*. Both can be classed (stepped bins) or unclassed (continuous).

## Rules

Allowed:

* Give categorical hues different lightnesses too, so they survive grayscale and color blindness.
* Use two or more hues across a sequential ramp; it separates steps better than one hue.
* Put the diverging midpoint on a meaningful value: zero, the median, parity.
* Gray out "other", "misc." and "no data".
* Borrow tested palettes: [ColorBrewer](https://colorbrewer2.org/), Datawrapper's.

Not Allowed:

* More classes than readers can match to a legend. People reliably tell 5--8 shades of one hue apart.
* A diverging scale on data without a meaningful center.

Marks need 3:1 against the background (WCAG 1.4.11). See [Contrast and Accessibility](004-contrast-and-accessibility.md).

---

[Last modified: 2026-12-04]{.note-modified}
