---
title: Project Structure
description: "Splitting a marimo app between its notebook and reusable Python modules."
---

## Start with one job

I reach for marimo when a page has one clear purpose and most of its logic is already in Python. Start with one working flow and built-in controls. Add custom HTML or CSS for a concrete gap, not to recreate a frontend framework. Choose a frontend with an explicit application architecture when navigation, permissions, or complex client-side interactions become the primary work.

## Keep boundaries visible

```text
{app-directory}/
├── {notebook}.py       # Layout, controls, and reactive wiring
├── {data_module}.py    # I/O, parsing, validation, and transformations
├── assets/             # App-owned source artwork and exported icons
├── tests/              # Tests for data logic and representative fixtures
├── Dockerfile          # Reproducible app image, when containerized
└── compose.yaml        # A stack for this app, when deployed with Compose
```

This is a shape, not a naming mandate. Keep the notebook thin and move code out when it needs independent tests or is useful without the UI. Keep secrets and generated runtime state out of Git. Pin marimo and its runtime dependencies through the project's existing dependency workflow; use the same resolved versions in preview and deployment.

I give independently deployed apps their own stacks: changing one should not recreate another. Related views of the same data and release lifecycle can stay together. Don't introduce a separate service just to move a few lines out of the notebook.

***

[Last modified: 2026-12-04]{.note-modified}
