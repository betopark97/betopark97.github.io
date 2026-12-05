# Concepts

## The Pieces

::: {.table-responsive}

| Piece    | What it is                                                                                                     | Example                                     |
| -------- | -------------------------------------------------------------------------------------------------------------- | ------------------------------------------- |
| Formula  | A package definition for a command-line tool or library, usually installed from a prebuilt binary (a *bottle*) | `brew install wget`                         |
| Cask     | A package definition for a macOS desktop app, font or vendor-built binary, installed as the vendor ships it    | `brew install --cask google-chrome`         |
| Tap      | A Git repository of extra formulae and casks beyond the built-in ones                                          | `brew tap <user>/<repo>`                    |
| Cellar   | Where formulae are installed                                                                                   | `/opt/homebrew/Cellar/<formula>/<version>/` |
| Caskroom | Where casks are staged                                                                                         | `/opt/homebrew/Caskroom/<cask>/<version>/`  |

:::

Formulae and casks are *what* is installed; the Cellar and the Caskroom are *where*.

## Where Things Land

Homebrew never runs a program from where it stores it. It links:

* a formula's executables into `/opt/homebrew/bin/`, pointing into the Cellar
* a cask's app into `/Applications/` (moved there, not linked)
* a cask's command-line binary into `/opt/homebrew/bin/`, pointing into the Caskroom

::: {.term}

```{#cb1 .shell .number-lines}
readlink -f "$(which <command>)"   # which Cellar or Caskroom folder a command really runs from
```

:::

Every upgrade installs into a **new `<version>` folder** and re-points the link. That is why anything done to the files of one version, such as clearing a flag in [Gatekeeper and Quarantine](005-gatekeeper-and-quarantine.md), does not carry over to the next.

## Formula or Cask?

The difference that matters day to day is who built the files. A formula's bottle is built by Homebrew. A cask is the vendor's own download, signed (or not) by the vendor, so macOS's download checks apply to casks and not to formulae --- see [Gatekeeper and Quarantine](005-gatekeeper-and-quarantine.md).

---

[Last modified: 2026-12-04]{.note-modified}
