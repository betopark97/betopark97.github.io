---
title: Setup
description: "Installing and getting started with the Herdr desktop app."
---
## Installation

```shell
brew install --cask herdr-app
```

The app installs or updates herdr-core when it finds none it can use. To install the core on its own, such as on a remote machine:

```shell
curl -fsSL https://releases.herdr.dev/core/install.sh | sh
```

Both put their commands in `~/.local/bin`, so it must be on `PATH`.

## Quick Start

Open Herdr. Use a **space** for each repo and a **tab** for each task.

From any terminal, the same terminals are reachable through `hc`:

```shell
hc ls               # live terminals
hc attach <t>       # take one over
```

To detach from an attached terminal:

`ctrl+\`

Closing the app leaves every terminal running. To actually stop the core:

```shell
hc server stop
```

Kept terminals get fresh shells in their last folders on the next start, not their old programs.

***

[Last modified: 2026-12-04]{.note-modified}
