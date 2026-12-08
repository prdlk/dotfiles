# Theme

The palette is **cyberdream** ([cyberdream.nvim](https://github.com/scottmckendry/cyberdream.nvim)). The font is **Victor Mono Nerd Font**. On Omarchy, the desktop layer recolors tmux, lazygit, the tmux palette and the terminal with the active Omarchy theme.

## Palette

| Name | Color | Name | Color |
| --- | --- | --- | --- |
| background | `#16181a` | blue (local accent) | `#5ea1ff` |
| panel | `#1e2124` | cyan | `#5ef1ff` |
| selection / line | `#3c4048` | green | `#5eff6c` |
| active tab plate | `#243348` | yellow | `#f1ff5e` |
| foreground | `#ffffff` | orange | `#ffbd5e` |
| muted (grey) | `#7b8496` | red | `#ff6e5e` |
| purple | `#bd5eff` | magenta | `#ff5ef1` |
| pink | `#ff5ea0` | light pink | `#ffaecf` |

## Per tool

| Tool | Theme source | Selected |
| --- | --- | --- |
| tmux (tabs, popups, palette) | `tmux.conf` options `@tab-*`, `dot_config/tmux-palette/theme.json` | Yes. On Omarchy, the theme files of the desktop layer override them. |
| Starship | ANSI color names | Follows the terminal |
| fish | `themes/cyberdream.theme` | No: run `fish_config theme save cyberdream` once per machine |
| fzf, `pick` | `FZF_DEFAULT_OPTS`, `pick` options | Yes, no background (`bg:-1`) |
| atuin | `themes/cyberdream.toml` | Yes |
| lazygit, lazydocker | Border and selection colors in their config | Yes. On Omarchy, lazygit takes the theme colors. |
| bat | `themes/cyberdream.tmTheme` | Dark terminals; `ansi` on light ones |
| yazi | Built-in theme (ANSI). Flavors `cyberdream`, `cherry-blossom`, `ii-auto` ship but are not selected. | Built-in |
| git (delta) | `[delta "dark"]` / `[delta "light"]` | `dark` |
| nvim | Its own repo | cyberdream |
| omp | `dot_omp/private_agent/themes/`: `cyberdream`, `cherry-blossom`, `omarchy` | `omarchy` (dark and light) |

CherryBlossom variants ship for atuin and yazi, but are not selected.

## ANSI colors

Tools that use ANSI color names (Starship, bat `ansi`, yazi) get the terminal palette. Two themes, for comparison:

| Name | cyberdream | Hazy Peak (light) |
| --- | --- | --- |
| `blue` | `#5ea1ff` | `#333333` |
| `purple` | `#bd5eff` | `#3d3d3d` |
| `red` | `#ff6e5e` | `#c67777` |
| `green` | `#5eff6c` | `#5e5e5e` |
| `cyan` | `#5ef1ff` | `#525252` |
| `yellow` | `#f1ff5e` | `#727272` |
| `bright-black` | `#7b8496` | `#8a8a8a` |
