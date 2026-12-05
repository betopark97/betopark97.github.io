---
title: Preview and Deployment
description: "Previewing a marimo app away from production and verifying the deployed build."
---

## Review the actual app without touching production

Run the app from a separate checkout, bound to loopback on an unused port. Use `--watch` for notebook edits; restart after changing startup configuration or imported helpers rather than assuming they reloaded. Use the [marimo CLI reference](https://docs.marimo.io/cli/) for flags in the installed version.

```sh
marimo check --strict "$NOTEBOOK"
marimo run "$NOTEBOOK" --watch --headless --host 127.0.0.1 --port "$PREVIEW_PORT"
```

For review from another device, expose only that preview through a private route with an unused listener. Keep the production listener unchanged, and remove the preview route after review. A private route controls who can connect; it does not isolate production data. Give write-capable previews separate data and credentials.

## Test the main flow at real sizes

Start at 393 × 852 CSS pixels in portrait, then check a narrower viewport and desktop. Verify the primary controls are usable, pages don't overflow horizontally, and loading, empty, and failure states stay legible. Check from a real phone when the result depends on the device or OS, including home-screen icons.

## Verify release in layers

1. Run unit tests for the data logic, strict notebook checks, and the Compose config check if applicable. Config validation does not build the image or verify bind mount paths. Check those paths and permissions in the actual deployment checkout.
2. Confirm that checkout contains the intended revision. Rebuild the image and recreate the intended service when packaged assets change; restarting the old container is not a rebuild. If access to the container engine is denied, use the authorized operator workflow rather than changing socket permissions for a one-off release.
3. Open the deployed app and exercise the changed behavior. For icons, use the byte comparison in [Branding and Icons](003-branding-and-icons.md). A live page alone does not prove the new revision is running.

***

[Last modified: 2026-12-04]{.note-modified}
