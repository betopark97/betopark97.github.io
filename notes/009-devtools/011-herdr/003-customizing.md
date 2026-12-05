# Customizing

The whole app is files in `~/.config/herdr-app/`, and the window redraws from them within a second of a save. Nothing in the default window is special: the sidebar, tab bar and status bar are mods, placed by a layout, like anything I write. The app rewrites `AGENTS.md` there on every start; it is the full reference for this version, so point an agent at it.

## Which File Decides What

::: {.table-responsive}

| File                               | Decides                                                                                                   |
| ---------------------------------- | --------------------------------------------------------------------------------------------------------- |
| `layouts/<name>.json`              | the window: which blocks exist, where, how big, and the layout's own look                                 |
| `settings.json`                    | me: zoom, sounds, fonts, theme and colours where the layout sets none, worktree directory, core binary    |
| `keys.json`                        | what every key does                                                                                       |
| `themes/<name>.json`               | a colour theme: `background`, `foreground`, `selection`, `cursor`, 16 `ansi`, optional `colors` overrides |
| `mods/<name>/`                     | panels: `main.js` (JavaScript describing native GPUI elements) and `mod.json`                             |
| `programs.json`                    | how programs show: name, icon, tile                                                                       |
| `~/.config/herdr-core/config.toml` | the core: `notes`, `shell`, `draft_wait` (see `hc --help`)                                                |

:::

The same map as a picture of the window, with herdr-core and machines below it: [Architecture diagram](architecture-diagram.canvas). Open it in Obsidian; the rendered site does not show canvases.

A layout says **where** each part sits and how big it is; a mod says **what** that part draws; a theme is **colours only** (terminal background, foreground, cursor, selection, 16 ANSI colours, from which panel colours derive). Fonts, sizes and spacing are never in a theme: they sit on the layout root, or in `settings.json` when the layout leaves them unset.

Herdr writes the rest (`view.json`, `shared.json`, `data/`, `frame/`, `layouts/.state/`); never edit those.

## Clone Before Changing Anything Shipped

Herdr's own layouts and mods are replaced whole on every start. An edited shipped file is moved aside to `<name>-edited` and the original restored.

**Allowed**

* Look on a shipped layout through `settings.json` (fonts, theme, colours, zoom).
* Structure or code on a clone:

::: {.term}

```{#cb2 .shell .number-lines}
herdr-app do layout.clone '{"name":"main","as":"main-edit"}'
herdr-app do mod.clone '{"name":"files","as":"files-edit"}'
```

:::

**Not Allowed**

* Editing `layouts/main.json` or anything under a shipped `mods/<name>/` directly.

A cloned layout still points at the shipped mods. To change one mod's code, clone that mod too and point the clone layout's `content.mod` at it. `main-edit` is my clone of `main`, with `files-edit` in place of `files`.

## How a Layout Works

A layout is a tree of nodes, one file per window. Four node types:

::: {.table-responsive}

| Type             | Does                                                                                                                                              |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `block`          | shows content: `{"mod": "<folder>", "props": {...}}`, `{"tab": "active"}` (the shown tab's panes), `{"terminal": "t7"}` or `{"agent": "focused"}` |
| `row` / `column` | children side by side / stacked                                                                                                                   |
| `stack`          | shows one child (`"active": "<id>"`), with an optional tab `header`                                                                               |

:::

Every node can take `id`, `size` (`{"px": 240}` or `{"weight": 2}`), `min`, `max`, `hidden`, and paint: `background`, `border`, `radius`, `shadow`, `padding`; rows and columns add `gap`, `divider`, `resizable`. Colours are theme names (`border`, `accent`, `chrome`) or `#rrggbb[aa]`.

The shipped `main`, by id:

::: {.term}

```{#cb3 .default .numberLines}
root (row)
├── sidebar (column, 268px)
│   ├── brand            workspace-chrome           46px
│   ├── sidebar-lists    spaces | agents
│   └── sidebar-footer   workspace-chrome (footer)  69px
└── work (column)
    ├── tabs             tabs                       42px
    ├── work-body (row)
    │   ├── main         the active tab's panes
    │   └── panel        files | changes (stack, hidden until opened)
    └── status           workspace-status           28px
```

:::

Switch layouts with `ctrl-shift-l`, or `herdr-app do layout.switch '{"name":"main-edit"}'`.

## Example: the Status Bar

The bar along the bottom (machine, branch, agent count, "needs you", the palette hint) is the `status` block, showing the `workspace-status` mod. Each part changes separately:

::: {.table-responsive}

| Want                 | Do, in a cloned layout                                                                           |
| -------------------- | ------------------------------------------------------------------------------------------------ |
| hide it              | `"hidden": true` on the `status` node                                                            |
| move it to the top   | move the `status` node above `tabs` in `work`\'s children                                        |
| make it taller       | change its `size`                                                                                |
| change what it shows | `mod.clone` `workspace-status`, edit its `main.js`, point `status`\'s `content.mod` at the clone |

:::

The mod is 30 lines: it reads `spaces()`, `agents()` and `theme()` from the `herdr` module and draws a row. The other shipped mods read the same way and are the best examples.

## Look

A layout's own look wins; `settings.json` fills what it leaves unset; the theme picker overrides both. Look keys go on the layout root: `theme` (`graphite`, `ink`, `moss`, `paper`, a `themes/` file, or `{"light": ..., "dark": ...}`), `colors`, `font`, `font_size`, `font_weight`, `ui_font`, `terminal_padding`, `terminal_opacity`, `terminal_line_height`. The root also takes `window_blur`, `titlebar: "none"` and `preview` (the picture Settings shows).

How each pane is framed is set on the tab block's `pane`: `gap`, `radius`, `background`, `border`, `focus`, an optional `header` mod per pane, and `lone` (frame a tab's only pane too).

## Mods

A folder under `mods/` with `main.js` (default-exports a class extending `View`) and `mod.json` (`{"place": "right" | "left" | "top" | "bottom" | "none", "size": 320}`). Saving reloads it in place. No HTML, CSS, DOM or `setTimeout`; the type files `gpui-kit.d.ts` and `herdr.d.ts` beside `AGENTS.md` are the truth for this version.

::: {.term}

```{#cb4 .shell .number-lines}
herdr-app check ~/.config/herdr-app/mods/<name>   # after every change
```

:::

## Keys

Sections in `keys.json`, most specific wins: `terminal` over `layout:<name>` over `global`; `mod:<name>` for a mod's own keys. An action is a command (`tab.new`, `pane.split:right`), `send:<text>`, `<mod>.<command>`, or `terminal` to hand the key to the program. Editing the file at all makes it mine: new default shortcuts then have to be added by hand.

## When It Breaks

* An invalid file keeps the last good version and writes why to `<name>.error` (`layout.error`, `keys.error`, `settings.error`). Check after every edit.
* `herdr-app shot` saves the window as a PNG, for checking spacing and colours.
* `ctrl-alt-shift-escape` always works: it sets the shown layout and `keys.json` aside and goes back to `main`.

Layouts others made are at [herdr.dev/layouts](https://herdr.dev/layouts/), mods at herdr.dev/mods.

---

[Last modified: 2026-12-04]{.note-modified}
