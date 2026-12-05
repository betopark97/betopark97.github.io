---
title: "Editable Masters and Exports"
description: "Keeping editable Aseprite masters and exporting still sprites and animations."
---

## Keep the master and the deliverable separate
Save a layered `.aseprite` master when you use Aseprite. Export a transparent PNG for a still or selected frame; export a numbered PNG sequence or a sprite sheet for multiple frames. A sprite sheet packs frames into one image; keep frame order, bounds, and duration metadata alongside the sheet when the consumer needs timing. A flattened PNG does not replace the editable master.
Default to native pixel dimensions. If you need a larger raster export, use integer scaling and preserve hard edges. Do not let a downstream crop move the shared origin from frame to frame. For a web UI, check its actual rendering and background rather than assuming the export is sufficient.

## Verify
Open the exported image independently of the editor. Check dimensions, alpha, framing, and the intended frame order. Compare the rendered result next to the original poses at their real display sizes.

[Official: Exporting](https://www.aseprite.org/docs/exporting/) · [Sprite sheets](https://www.aseprite.org/docs/sprite-sheet/)

***

[Last modified: 2026-12-04]{.note-modified}
