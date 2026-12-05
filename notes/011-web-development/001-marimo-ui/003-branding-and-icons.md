---
title: Branding and Icons
description: "Reusing one app mark in the header, browser tab, and home-screen icon."
---

## Design one mark for three surfaces

I start with one editable SVG and check its silhouette at 16 px before adding detail. Make it original to the new app; reference other apps for restraint and legibility, not their artwork or palette. Use it next to a semantic `h1`; if the title already names the app, make the mark decorative (`alt=""`). Export a multi-size ICO (16, 32, 48 px) and a 180 × 180 PNG with a solid background for an Apple touch icon.

## Match the pinned server's icon wiring

Inspect the initial HTML and request the icon URLs before a notebook session starts. Prefer a supported configuration option if the target deployment exposes one. Don't rely on adding a late tag from a notebook cell; browser requests for tab and touch icons can happen before that cell runs. A trusted, local SVG embedded as a data URI avoids a separate request for the header mark.

For the pinned CLI image where the initial HTML already references `favicon.ico` and `apple-touch-icon.png`, I replace only those two bundled assets at build time. This is version-specific packaging, not a public marimo API. Copy the required files from a small build context, locate the installed package's `_static` directory through `marimo.__file__`, and fail the build if either expected destination is missing. Recheck initial HTML and asset serving after a version bump. For a host-native preview, use isolated dependencies rather than modifying a shared installation.

## Verify exact bytes

Fetch both icon URLs from the running app and compare the bodies to the expected files. `200 OK` can still mean you're serving the old default icons. Verify the header image loads and the heading remains legible on narrow screens. After deployment, check the HTTP response before blaming browser caches. Treat reinstalling an iOS home-screen shortcut as a separate device check, not something a desktop browser test proves.

***

[Last modified: 2026-12-04]{.note-modified}
