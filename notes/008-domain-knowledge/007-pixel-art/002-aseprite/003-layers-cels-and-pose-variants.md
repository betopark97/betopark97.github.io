---
title: "Layers, Cels, and Pose Variants"
description: "Using Aseprite layers and cels to share artwork across aligned poses."
---

## Separate what changes from what stays
A **frame** is one image in the timeline; a **layer** is a stack position; a **cel** holds the pixels at one layer/frame intersection. Start with just enough layers to iterate: base silhouette, face or highlights, action prop, and shadow only if those elements benefit from independent edits. Keep the background transparent when the UI supplies its own backdrop.
Duplicate a starting frame for a new pose so scale, origin, and palette stay consistent. Then redraw the silhouette where an action requires it. Use linked cels only for genuinely shared pixels; independent edits belong in independent cels. Preserve a common registration point across state poses to avoid showing a fake jump when the UI swaps assets.

## Verify
Toggle the face or prop layer, then step across frames. Check which cels should change together. View all poses together on the same baseline rather than centering each one by its visible bounds.

[Official: Basics](https://www.aseprite.org/docs/basics/) · [Sprite structure](https://www.aseprite.org/docs/sprite/) · [Layers](https://www.aseprite.org/docs/layers/)

***

[Last modified: 2026-12-04]{.note-modified}
