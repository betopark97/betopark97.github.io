---
title: Everyday Commands
description: "Everyday Homebrew commands for listing, installing, updating, and upgrading packages."
---
## Install

Search for the package first (`brew search <name>`, or the web). A formula and a cask install differently:

```shell
brew install <formula>          # command-line tool or library
brew install --cask <cask>      # desktop app, font, vendor binary
```

## List

```shell
brew list        # every formula and cask
brew leaves      # only formulae nothing else depends on — what I actually asked for
```

## Update and Upgrade

`update` refreshes Homebrew's own package definitions. `upgrade` installs newer versions of what is installed.

```shell
brew update
brew upgrade                    # everything outdated
brew upgrade <formula|cask>     # one package
brew outdated                   # what an upgrade would touch
```

### Allowed / Not Allowed

| Allowed | Not Allowed |
| --- | --- |
| Quit a cask app before upgrading it | Upgrading an app while it is running. Its files are replaced underneath it; an app that hosts other processes (a VM, containers) can crash and take them down |
| Check `brew outdated` before a bulk `brew upgrade` | Running a bulk upgrade from inside something one of the upgraded casks hosts |

After an upgrade, a cask's command-line tool may refuse to run: see [Gatekeeper and Quarantine](005-gatekeeper-and-quarantine.md).

***

[Last modified: 2026-12-04]{.note-modified}
