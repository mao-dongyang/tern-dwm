<div align="center">

# tern-dwm

**为 [Tern](https://github.com/stencil-hq/tern) 终端带来 dwm 风格的 master/stack 平铺布局。**

新开的块自动占据主区，其余的块整齐地堆在右侧。<br>
不用鼠标，不用手动分屏，不用拖分隔线。

[![License: GPL v3](https://img.shields.io/github/license/mao-dongyang/tern-dwm?color=blue)](LICENSE)
[![Tern plugin](https://img.shields.io/badge/Tern-plugin-7c3aed)](https://github.com/stencil-hq/tern)
[![Written in Luau](https://img.shields.io/badge/written%20in-Luau-00a2ff)](https://luau.org)
[![GitHub stars](https://img.shields.io/github/stars/mao-dongyang/tern-dwm?style=flat&color=yellow)](https://github.com/mao-dongyang/tern-dwm/stargazers)
[![Last commit](https://img.shields.io/github/last-commit/mao-dongyang/tern-dwm)](https://github.com/mao-dongyang/tern-dwm/commits/main)

[English](README.md) · 简体中文

<img src="assets/layout.svg" alt="master/stack 布局从 1 个块增长到 4 个块" width="100%">

</div>

## 为什么

Tern 的分屏完全听你指挥，结果就是块得手动摆放。[dwm](https://dwm.suckless.org) 二十年前就为 X11 窗口解决了这个问题：
左边一块 **master** 放你正在干的事，右边一列 **stack** 放其余的，布局自己维护自己。tern-dwm 把这套模型搬到了 Tern 的块上。

## 功能

- 🧱 **自动平铺**：每个新块成为 master，其余块在右侧等高堆叠。
- ♻️ **自动修复**：关掉一个块，整个标签页自动重新平铺。焦点优先移向下一低权重块，关闭栈底时退回上一块。块移动时里面的程序照常运行。
- 🔁 **与 master 交换**：把当前块提升为 master，或者让 master 和栈顶互换。
- 🎯 **键盘轮换焦点**：按 master → stack 的顺序循环切换。
- ↔️ **调整 master 宽度**：按固定步长加宽或收窄主区。
- 🏷️ **dwm 风格的 tag**：把当前块发送到第 1–9 个标签页；超过现有标签数时新建一个。
- 🪟 **按标签页浮动**：让某个标签页退出自动平铺，随时再恢复。

## 安装

```sh
tern plugin install github.com/mao-dongyang/tern-dwm
```

或者在 Tern 里：**偏好设置 › 插件 › 安装…**，粘贴 `github.com/mao-dongyang/tern-dwm`。

本地开发时用链接安装，改完执行 `tern plugin reload dwm-layout` 即可生效：

```sh
git clone https://github.com/mao-dongyang/tern-dwm
tern plugin link ./tern-dwm
```

## 快捷键

| 按键 | 功能 | 命令 id |
|------|------|---------|
| `alt+shift+enter` | 新建终端作为 master | `plugin.dwm-layout.new_shell` |
| `alt+j` | 聚焦下一个块 | `plugin.dwm-layout.next` |
| `alt+k` ¹ | 聚焦上一个块 | `plugin.dwm-layout.previous` |
| `alt+enter` ¹ | 当前块与 master 交换 | `plugin.dwm-layout.promote` |
| `alt+l` | 加宽 master | `plugin.dwm-layout.grow_master` |
| `alt+h` ¹ | 收窄 master | `plugin.dwm-layout.shrink_master` |
| `alt+t` ¹ | 平铺当前标签页（恢复自动平铺） | `plugin.dwm-layout.tile` |
| `alt+f` ¹ | 浮动当前标签页（停止自动平铺） | `plugin.dwm-layout.float` |
| `alt+shift+1` … `alt+shift+9` | 把块发送到第 *n* 个标签页 | `plugin.dwm-layout.send_to_n` |
| `alt+m` ¹ | 放大当前块（Tern 内置，相当于 dwm 的 monocle） | `zoom` |
| `alt+shift+c` ¹ | 关闭块（Tern 内置） | `close_pane` |

¹ 这些组合键已被 Tern 默认占用，插件无法覆盖默认绑定。请加到 Tern 的 `settings.json`：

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

**关闭块的快捷键需要手动配置。** 由于 Tern 的插件快捷键绑定限制，安装插件后必须在 `settings.json` 中按上面的示例将 `alt+shift+c` 绑定到内置的 `close_pane` 命令。DWM 的关闭后焦点切换逻辑会通过该命令生效。

所有命令也都能在命令面板里以 **DWM:** 开头找到。

## 工作原理

```mermaid
flowchart LR
    N["新建块<br/>(alt+shift+enter 或任意分屏)"] --> P[提升为 master]
    S["alt+shift+N<br/>发送到标签页 N"] --> P
    W["alt+enter<br/>与 master 交换"] --> P
    P --> T["平铺<br/>master 在左 · stack 在右 · 等高"]
    C[块关闭] --> T
    F["alt+f<br/>浮动"] -. 标签页退出 .-> T
    R["alt+t<br/>平铺"] -. 标签页恢复 .-> T
```

插件监听 Tern 的 `pane_created`、`pane_closed`、`tab_closed` 事件，通过移动块重建布局：第二个块放在 master 右边，
之后每个块放在前一个下面，最后把栈均分高度。移动块不会重启里面的程序。

## 配置

打开 `window.luau`，修改顶部的常量：

```lua
local MFACT_STEP = 8 -- 每次 Alt+H / Alt+L 调整的列数
```

## 灵感来源

- **[dwm](https://dwm.suckless.org)**（suckless.org）：master/stack 的 `tile` 布局、`mfact`、`zoom`（与 master 交换）、
  `focusstack` 和 tag。本插件的大部分概念都借自它的 `config.def.h`。
- 延续了 dwm 布局的平铺窗口管理器：[xmonad](https://xmonad.org)（`Tall`）和 [awesome](https://awesomewm.org)（`tile`）。

## 基于

- **[Tern](https://github.com/stencil-hq/tern)**：本插件扩展的终端复用器，以及它的 Luau 插件 SDK。
- **[Luau](https://luau.org)**：Tern 插件使用的快速、渐进类型的 Lua 方言。
- 已打上 [`tern-plugin`](https://github.com/topics/tern-plugin) 标签。更多插件见 [Awesome Tern](https://github.com/theblazehen/awesome-tern)。

## 参与贡献

欢迎提 Issue 和 PR。符合 dwm 精神的方向：更多布局（底部栈、按标签页的 monocle）、`nmaster`、按标签页的 `mfact`。

## Star 趋势

<a href="https://star-history.com/#mao-dongyang/tern-dwm&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=mao-dongyang/tern-dwm&type=Date&theme=dark">
    <img alt="Star 趋势图" src="https://api.star-history.com/svg?repos=mao-dongyang/tern-dwm&type=Date" width="600">
  </picture>
</a>

## 许可证

[GPL-3.0-or-later](LICENSE)。你可以自由使用、研究、分享和修改；衍生作品必须以相同条款继续保持自由软件。
