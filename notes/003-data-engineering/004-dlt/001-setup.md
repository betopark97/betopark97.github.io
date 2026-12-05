# Setup

## Installation

::: {.term}

```{#cb1 .shell .number-lines}
uv add dlt
```

:::

To have a way to visualize your dlt pipelines in marimo install the following packages. Let's add it to your dev packages with a `--dev` flag as it's helpful for development not production.

::: {.term}

```{#cb2 .default .numberLines}
uv add --dev "dlt[hub]" marimo pyarrow ibis-framework numpy
```

:::

---

[Last modified: 2026-12-04]{.note-modified}
