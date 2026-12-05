# Setup

## Installation

::: {.term}

```{#cb1 .shell .number-lines}
brew install --cask herdr-app
```

:::

The app installs or updates herdr-core when it finds none it can use. To install the core on its own, such as on a remote machine:

::: {.term}

```{#cb2 .shell .number-lines}
curl -fsSL https://releases.herdr.dev/core/install.sh | sh
```

:::

Both put their commands in `~/.local/bin`, so it must be on `PATH`.

## Quick Start

Open Herdr. Use a **space** for each repo and a **tab** for each task.

From any terminal, the same terminals are reachable through `hc`:

::: {.term}

```{#cb3 .shell .number-lines}
hc ls               # live terminals
hc attach <t>       # take one over
```

:::

To detach from an attached terminal:

`ctrl+\`

Closing the app leaves every terminal running. To actually stop the core:

::: {.term}

```{#cb4 .shell .number-lines}
hc server stop
```

:::

Kept terminals get fresh shells in their last folders on the next start, not their old programs.

---

[Last modified: 2026-12-04]{.note-modified}
