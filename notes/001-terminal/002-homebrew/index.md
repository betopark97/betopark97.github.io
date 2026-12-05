# Homebrew

Homebrew is the package manager for macOS: it installs, upgrades and removes command-line tools and desktop applications from the terminal. Pinned to Homebrew 7.0 on Apple silicon (`/opt/homebrew`) and macOS 26. Linux Homebrew, the Mac App Store (`mas`) and the other package managers a `Brewfile` can drive are out of scope.

## Reading Path

::: {.table-responsive}

| Page                                                          | What it answers                                                                                |
| ------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| [Concepts](001-concepts.md)                                   | What are formulae, casks, taps, the Cellar and the Caskroom, and where does each live on disk? |
| [Setup](002-setup.md)                                         | How do I install Homebrew on a new Mac?                                                        |
| [Everyday Commands](003-everyday-commands.md)                 | How do I install, list, update and upgrade what I have?                                        |
| [Brewfile](004-brewfile.md)                                   | How do I back up everything installed and restore it on another machine?                       |
| [Gatekeeper and Quarantine](005-gatekeeper-and-quarantine.md) | Why does a cask I just installed or upgraded refuse to run, and when is it safe to unblock it? |

:::

Mid-task and just need the loop: `brew update && brew upgrade`, then `brew bundle dump --force --file=<Brewfile>`. A command-line tool from a cask that dies with exit 137 right after an upgrade: [Gatekeeper and Quarantine](005-gatekeeper-and-quarantine.md).
