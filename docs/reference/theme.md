# Theme

The default palette off Omarchy is **Hazy Peak** ([omarchy-hazy-peak](https://github.com/prdlk/omarchy-hazy-peak)), monochrome graphite and fog grey with one muted red. The cyberdream theme files still ship (Omarchy can switch to cyberdream) and remote hosts take cyberdream accents. The font is **Victor Mono Nerd Font**. On Omarchy, the desktop layer recolors tmux, lazygit, the tmux palette and the terminal with the active Omarchy theme.

## Palette

| Name | Color | Name | Color |
| --- | --- | --- | --- |
| background | `#1f1f1f` | accent (local) | `#e0e0e0` |
| panel | `#2b2b2b` | red (the one hue) | `#c67777` |
| selection / line | `#3d3d3d` | green | `#aaaaaa` |
| active tab plate | `#464646` | yellow | `#9a9a9a` |
| foreground | `#cccccc` | orange | `#a2a2a2` |
| bright foreground | `#eeeeee` | magenta | `#d6d6d6` |
| muted (grey) | `#767676` | cyan | `#b6b6b6` |
| dark foreground | `#9a9a9a` | blue | `#e0e0e0` |

## Per tool

| Tool | Theme source | Selected |
| --- | --- | --- |
| tmux (tabs, popups, palette) | `tmux.conf` options `@tab-*`, `dot_config/tmux-palette/theme.json` | Yes. On Omarchy, the theme files of the desktop layer override them. |
| Starship | ANSI color names | Follows the terminal |
| fish | `themes/cyberdream.theme` | No: run `fish_config theme save cyberdream` once per machine |
| fzf, `pick` | `FZF_DEFAULT_OPTS`, `pick` options | Yes, no background (`bg:-1`) |
| atuin | `themes/hazy-peak.toml` | Yes |
| lazygit, lazydocker | Border and selection colors in their config | Yes. On Omarchy, lazygit takes the theme colors. |
| bat | `themes/hazy-peak.tmTheme` | Dark terminals; `ansi` on light ones |
| yazi | Built-in theme (ANSI). Flavors `cyberdream`, `cherry-blossom`, `ii-auto` ship but are not selected. | Built-in |
| git (delta) | `[delta "dark"]` / `[delta "light"]` | `dark` |
| nvim | Its own repo | cyberdream |
| omp | `dot_omp/private_agent/themes/`: `cyberdream`, `cherry-blossom`, `omarchy` | `omarchy` (dark and light) |

cyberdream and CherryBlossom variants ship for atuin, cyberdream for bat, and both for yazi, but are not selected.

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
