# App and Core

Herdr is two programs: the app draws the window, herdr-core runs the terminals. The app is one client of the core; anything that speaks its API can be another.

## Which Is Which

::: {.table-responsive}

| Program                                                                    | What it is                                                             | Install                                                                                                  | Command                   | Config                             |
| -------------------------------------------------------------------------- | ---------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------- | ------------------------- | ---------------------------------- |
| Herdr app ([herdrdev/herdr-app](https://github.com/herdrdev/herdr-app))    | The desktop app, one client of herdr-core                              | `brew install --cask herdr-app` (Apple Silicon)                                                          | `herdr-app`               | `~/.config/herdr-app/`             |
| herdr-core ([herdrdev/herdr-core](https://github.com/herdrdev/herdr-core)) | A background server that keeps terminals and agents alive; draws no UI | installed by the app, or `curl -fsSL https://releases.herdr.dev/core/install.sh \| sh` (no brew formula) | `hc` (alias `herdr-core`) | `~/.config/herdr-core/config.toml` |

:::

## herdr-core

Both commands land in `~/.local/bin`, symlinked into `~/.local/share/herdr-core/current/`. Closing the app, updating it, or a crash leaves every terminal running in the core.

::: {.term}

```{#cb1 .shell .number-lines}
hc update           # update the core; running terminals keep running
hc run --bg claude  # Claude Code in a new terminal
hc --skill          # the whole manual, for an agent
```

:::

## Versions

The app updates itself in the background, so `brew info --cask herdr-app` shows the version brew installed, not the one running. Trust the app's Settings → Updates instead.

::: {.table-responsive}

| Check | Command               |
| ----- | --------------------- |
| App   | `herdr-app --version` |
| Core  | `hc --version`        |

:::

## Agent Status

Both the app and herdr-core read a terminal's status (working, done, needs you) from what its program reports over **OSC 7501**, the open Program Status Protocol. There is no list of known agents. A script can report one too:

::: {.term}

```{#cb2 .shell .number-lines}
printf '\e]7501;state=blocked:app=my-agent\e\\'
```

:::

## Customizing

Each program has its own config: the app in `~/.config/herdr-app/`, the core in `~/.config/herdr-core/config.toml`. See [Customizing](003-customizing.md).

---

[Last modified: 2026-12-05]{.note-modified}
