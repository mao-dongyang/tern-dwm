# tern-dwm

dwm-style master/stack pane tiling for [Tern](https://github.com/stencil-hq/tern).

```sh
tern plugin install github.com/mao-dongyang/tern-dwm
```

New panes become master; the rest stack on the right. Closing a pane re-tiles.

| Key | Action |
|-----|--------|
| `alt+shift+enter` | New terminal as master |
| `alt+j` | Focus next block |
| `alt+l` | Grow master |
| `alt+shift+1..9` | Send block to tab n |

Chords Tern's defaults already own can't be bound by a plugin. Add them to `settings.json`:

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
