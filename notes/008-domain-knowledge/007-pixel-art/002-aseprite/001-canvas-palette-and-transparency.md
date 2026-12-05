---
title: "Canvas, Palette, and Transparency"
description: "Aseprite canvas size, color mode, and transparency for small sprites."
---

## Choose the canvas and color mode
For small UI sprites, start with a 24 × 24 or 32 × 32 transparent canvas, then use one size across the set. In Aseprite, changing canvas bounds crops or pads the workspace; resizing the sprite changes the image samples. Do not resize existing art merely to get more room.
Use **RGB** if independent RGBA values or partial alpha matter. Use **Indexed** when swapping palette entries globally is part of the workflow: pixels point to swatches, so editing a swatch changes every pixel using it. Keep the transparent index distinct from opaque palette colors. Prefer a small palette picked for the background and the subject, not the full available color count.

## Verify
Erase a corner, preview over two contrasting backgrounds, then reopen an exported PNG. A clean square of background color is not transparency.

[Official: Color mode](https://www.aseprite.org/docs/color-mode/) · [Canvas size](https://www.aseprite.org/docs/canvas/) · [Resize](https://www.aseprite.org/docs/resize/)

***

[Last modified: 2026-12-04]{.note-modified}
