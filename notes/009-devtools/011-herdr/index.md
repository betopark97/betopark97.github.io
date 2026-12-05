# herdr

Herdr is a desktop app for running coding agents in terminals. The terminals live in herdr-core, a small server on the machine, so they keep running when the window closes, updates or crashes.

Current versions: Herdr app 0.1.16, herdr-core 0.1.21. Out of scope: the Herdr TUI (`brew "herdr"`), the original terminal app with its own server. It shares no agents with the app and is not installed here.

## Reading Path

::: {.table-responsive}

| Page                                | What it answers                                                                              |
| ----------------------------------- | -------------------------------------------------------------------------------------------- |
| [Setup](001-setup.md)               | how do I install the app and herdr-core, and run, attach to and stop terminals               |
| [App and Core](002-app-and-core.md) | how do the app and herdr-core split the work, and where is each configured                   |
| [Customizing](003-customizing.md)   | how do I change the window, a single part of it like the status bar, the look, keys and mods |

:::

If Herdr is not installed yet, start with [Setup](001-setup.md). To change one part of the window, go straight to [Customizing](003-customizing.md).
