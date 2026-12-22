<div align="center">

# tern-dwm

**dwm-style master/stack tiling for the [Tern](https://github.com/stencil-hq/tern) terminal.**

Open a block and it takes the big seat. Everything else stacks neatly on the right.<br>
No mouse, no manual splitting, no dragging dividers.

[![License: GPL v3](https://img.shields.io/github/license/mao-dongyang/tern-dwm?color=blue)](LICENSE)
[![Tern plugin](https://img.shields.io/badge/Tern-plugin-7c3aed)](https://github.com/stencil-hq/tern)
[![Written in Luau](https://img.shields.io/badge/written%20in-Luau-00a2ff)](https://luau.org)
[![GitHub stars](https://img.shields.io/github/stars/mao-dongyang/tern-dwm?style=flat&color=yellow)](https://github.com/mao-dongyang/tern-dwm/stargazers)
[![Last commit](https://img.shields.io/github/last-commit/mao-dongyang/tern-dwm)](https://github.com/mao-dongyang/tern-dwm/commits/main)

English · [简体中文](README.zh-CN.md)

<img src="assets/layout.svg" alt="Master/stack layout growing from 1 to 4 blocks" width="100%">

</div>

## Why

Tern splits blocks wherever you ask, which means you end up arranging them by hand.
[dwm](https://dwm.suckless.org) solved this for X11 windows twenty years ago: one **master** area on the
left for the thing you're working on, a **stack** on the right for everything else, and the layout
maintains itself. tern-dwm brings that model to Tern blocks.

## Features

- 🧱 **Automatic tiling.** Every new block becomes master; the rest stack on the right at equal heights.
- ♻️ **Self-healing.** Close a block and the tab re-tiles. Focus moves to the next lower-ranked block, or to the preceding block at the end of the stack. Running programs keep running while blocks move.
- 🔁 **Swap with master.** Promote the focused block to master, or swap master with the top of the stack.
- 🎯 **Keyboard focus cycling.** Walk blocks in master → stack order, wrapping around.
- ↔️ **Resizable master.** Grow or shrink the master column in fixed steps.
- 🏷️ **dwm-style tags.** Send the focused block to tab 1–9; past the last tab, a new tab is created.
- 🪟 **Floating per tab.** Opt a tab out of automatic tiling, re-tile it whenever you like.

## Install

```sh
tern plugin install github.com/mao-dongyang/tern-dwm
```

Or in Tern: **Preferences › Plugins › Install…** and paste `github.com/mao-dongyang/tern-dwm`.

Developing locally? Link the folder instead, so edits take effect on `tern plugin reload dwm-layout`:

```sh
git clone https://github.com/mao-dongyang/tern-dwm
tern plugin link ./tern-dwm
```

## Keybindings

| Key | Action | Command id |
|-----|--------|------------|
| `alt+shift+enter` | New terminal as master | `plugin.dwm-layout.new_shell` |
| `alt+j` | Focus next block | `plugin.dwm-layout.next` |
| `alt+k` ¹ | Focus previous block | `plugin.dwm-layout.previous` |
| `alt+enter` ¹ | Swap focused block with master | `plugin.dwm-layout.promote` |
| `alt+l` | Grow master | `plugin.dwm-layout.grow_master` |
| `alt+h` ¹ | Shrink master | `plugin.dwm-layout.shrink_master` |
| `alt+t` ¹ | Tile this tab (re-enable automatic tiling) | `plugin.dwm-layout.tile` |
| `alt+f` ¹ | Float this tab (stop automatic tiling) | `plugin.dwm-layout.float` |
| `alt+shift+1` … `alt+shift+9` | Send block to tab *n* | `plugin.dwm-layout.send_to_n` |
| `alt+m` ¹ | Zoom the focused block (Tern built-in, dwm's monocle) | `zoom` |
| `alt+shift+c` ¹ | Close block (Tern built-in) | `close_pane` |

¹ Tern's defaults already own these chords, and a plugin can't override a default binding.
Add them to your Tern `settings.json`:

```json
"keybinds": {
  "alt+enter": "plugin.dwm-layout.promote",
  "alt+k": "plugin.dwm-layout.previous",
  "alt+t": "plugin.dwm-layout.tile",
  "alt+f": "plugin.dwm-layout.float",
  "alt+h": "plugin.dwm-layout.shrink_master",
  "alt+m": "zoom",
  "alt+shift+c": "close_pane"
}
```

**Closing a block:** You must manually bind `alt+shift+c` to Tern's built-in `close_pane` action in `settings.json` (as shown above). Plugin installation cannot configure this shortcut automatically. DWM's close-focus behavior works with that built-in action.

Every command is also in the command palette under **DWM:**.

## How it works

```mermaid
flowchart LR
    N["block created<br/>(alt+shift+enter, any split)"] --> P[promote to master]
    S["alt+shift+N<br/>send to tab N"] --> P
    W["alt+enter<br/>swap with master"] --> P
    P --> T["tile<br/>master left · stack right · even heights"]
    C[block closed] --> T
    F["alt+f<br/>float"] -. tab opts out .-> T
    R["alt+t<br/>tile"] -. tab opts back in .-> T
```

The plugin listens for Tern's `pane_created`, `pane_closed` and `tab_closed` events and rebuilds the
layout by moving blocks: the second block goes right of master, each later one beneath the previous,
then the stack is evened out. Moving a block never restarts the program inside it.

## Configuration

Open `window.luau` and change the constant at the top:

```lua
local MFACT_STEP = 8 -- cells per Alt+H / Alt+L
```

## Inspired by

- **[dwm](https://dwm.suckless.org)** by suckless.org: the master/stack `tile` layout, `mfact`,
  `zoom` (swap with master), `focusstack` and tags. Most of this plugin's vocabulary is borrowed from `config.def.h`.
- The tiling window managers that carried dwm's layout forward:
  [xmonad](https://xmonad.org) (`Tall`) and [awesome](https://awesomewm.org) (`tile`).

## Built on

- **[Tern](https://github.com/stencil-hq/tern)**, the terminal multiplexer this plugin extends, and its Luau plugin SDK.
- **[Luau](https://luau.org)**, the fast, gradually typed Lua dialect Tern plugins are written in.
- Listed with the [`tern-plugin`](https://github.com/topics/tern-plugin) topic. More plugins live in
  [Awesome Tern](https://github.com/theblazehen/awesome-tern).

## Contributing

Issues and pull requests are welcome. Ideas that fit dwm's spirit: more layouts (bottom stack, monocle per tab),
`nmaster`, per-tab `mfact`.

## Star history

<a href="https://star-history.com/#mao-dongyang/tern-dwm&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=mao-dongyang/tern-dwm&type=Date&theme=dark">
    <img alt="Star history chart" src="https://api.star-history.com/svg?repos=mao-dongyang/tern-dwm&type=Date" width="600">
  </picture>
</a>

## License

[GPL-3.0-or-later](LICENSE). You can use, study, share and modify it; derivatives must stay free software under the same terms.
