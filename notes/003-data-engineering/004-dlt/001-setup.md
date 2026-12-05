---
title: Setup
description: "Installing dlt and the dependencies needed for a destination."
---
## Installation

```shell
uv add dlt
```

To have a way to visualize your dlt pipelines in marimo install the following packages. Let's add it to your dev packages with a `--dev` flag as it's helpful for development not production.

```
uv add --dev "dlt[hub]" marimo pyarrow ibis-framework numpy
```

***

[Last modified: 2026-12-04]{.note-modified}
