# Brewfile

A `Brewfile` lists what is installed so another machine can be brought to the same state. Homebrew Bundle reads it, and can track `brew`, `cask`, `tap`, `mas`, `vscode`, `go`, `cargo`, `uv`, `npm`, `flatpak`, `winget` and `krew` entries.

## Back Up

::: {.term}

```{#cb1 .shell .number-lines}
brew bundle dump --file=<path>/Brewfile            # first time
brew bundle dump --force --file=<path>/Brewfile    # overwrite to pick up new packages
```

:::

## Restore

::: {.term}

```{#cb2 .shell .number-lines}
brew bundle --file=<path>/Brewfile                 # install everything listed
brew bundle check --file=<path>/Brewfile           # report what is missing, install nothing
brew bundle --cleanup --file=<path>/Brewfile       # also uninstall anything NOT listed
```

:::

`--cleanup` removes software. Run `brew bundle check` first and read what it would change.

---

[Last modified: 2026-12-04]{.note-modified}
