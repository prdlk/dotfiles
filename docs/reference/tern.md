# Tern

[Tern](https://stencil.so/tern), Stencil's terminal, set up to look and type like [Ghostty](ghostty.md). Unlike Ghostty it runs no tmux: Tern's own tabs, splits and session daemon take tmux's place, so the chords that send tmux prefix keys in Ghostty run the matching Tern action here.

| | |
| --- | --- |
| Source | `dot_config/tern/`: `settings.json`, `themes/cyberdream.json`, `plugins/pane-keys/`, `hosts`, `private_known_hosts` |
| Target | `~/.config/tern/` |
| Install | Tern's own installer (`~/.local/bin/tern`); not in `.chezmoidata/packages.yaml` |

`settings.json` and the theme are symlinks into the repo (symlink mode), so edits made in Settings write here. Tern keeps window sizes and other per-device state in `~/.local/state/tern/state.json`, not in `settings.json`. After editing the file by hand, run **Reload settings** (`ctrl+shift+.`).

## Options

What each setting matches in Ghostty's `config`:

| Setting | Value | Ghostty |
| --- | --- | --- |
| `theme` / `theme_dark` | `Dark` / `cyberdream` | `theme = cyberdream`. `themes/cyberdream.json` is `tern themes import` of `dot_config/ghostty/themes/cyberdream`; re-import after changing that file. Tern does not follow the Omarchy theme the way Ghostty does |
| `font_family` | `OpenMono Condensed Light` | `font-family` + `font-style`; italic follows as Light Italic |
| `font_family_bold` / `font_family_bold_italic` | `OpenMono Condensed SemiBold` | `font-style-bold` / `font-style-bold-italic`. Nerd Font icons come from Tern's built-in fallback faces |
| `font_size` | `16` (px) | `font-size = 12` (points, 16 px at Linux's 96 DPI) |
| `adjust_cell_height` | `15%` | `adjust-cell-height` |
| `padding_x` / `padding_y` | `8` / `6` | `window-padding-x/y` |
| `opacity` | `85` | `background-opacity = 0.85`; the gloss shader has no Tern equivalent |
| `cursor.shape` | `underline` (blinking, the default) | `cursor-style` |
| `files.vim_mode` | `true`: Vim modal editing in file blocks' code views | — |
| `scrollback_lines` | `50000` | tmux's `history-limit` |
| `confirm_close` | `never` | `confirm-close-surface = false` |
| `link_click` / `link_target` | `Command` (ctrl+click) / `Browser` | `link-url` |
| `keymap` | `ghostty`: Ghostty's default chords under the overrides below | — |

`copy_on_select` stays off: Ghostty's `copy-on-select = primary` never touches the clipboard, and a middle-click pastes the primary selection in Tern by default (`middle_paste = desktop`).

## Keybindings

`keybinds` in `settings.json`, named after [Ghostty's](ghostty.md#keybindings). On macOS the `ctrl+shift` chords stay as they are; Tern's own cmd chords cover copy, paste, tabs and splits there.

| Key | Tern action | Ghostty sends |
| --- | --- | --- |
| `ctrl+=` / `ctrl+plus` / `ctrl+minus` / `ctrl+0` | Font size up / down / reset | same |
| `super+n` / `super+shift+enter` | New window | same |
| `super+enter` / `ctrl+shift+o` | Switch session | `prefix o` |
| `ctrl+space` | Command palette | tmux palette |
| `ctrl+backspace` / `ctrl+shift+backspace` | Mission Control | `prefix E` (tmux-expose) |
| `ctrl+tab` / `ctrl+page_down` / `ctrl+shift+k` | Next tab (`ctrl+tab` switches a browser block's tabs first) | `prefix n` |
| `ctrl+shift+tab` / `ctrl+page_up` / `ctrl+shift+h` | Previous tab | `prefix p` |
| `ctrl+shift+.` | Reload settings | reload config |
| `ctrl+shift+f` | Show/hide Files | `prefix y` (yazi) |
| `ctrl+shift+e` | Open file… | `prefix f` (fff) |
| `ctrl+shift+g` | New git block | `prefix g` (lazygit) |
| `ctrl+shift+w` | Close tab | `prefix k` |
| `ctrl+shift+r` | Rename tab | `prefix r` |
| `ctrl+shift+l` / `ctrl+shift+j` | Split right / down | `prefix v` / `prefix h` |
| `ctrl+shift+x` | Close block | `prefix x` |
| `ctrl+shift+enter` / `ctrl+shift+z` | Zoom block | `prefix z` |
| `ctrl+shift+page_up` | Find in scrollback | `prefix [` (copy mode) |
| `ctrl+shift+/` | Show all commands | `prefix ?` |
| `ctrl+shift+n` | New session | `prefix C` |
| `ctrl+shift+a` | Show running tabs (agents at work) | `prefix S` (workmux dashboard) |
| `ctrl+shift+s` | Show/hide sidebar | `prefix W` (workmux sidebar) |
| `ctrl+shift+q` | Unbound, passed to the program (Tern would close the tab) | `prefix d` (detach) |
| `ctrl+h` / `ctrl+j` / `ctrl+k` / `ctrl+l` | Focus the pane left / down / up / right, vim-aware ([pane-keys](#pane-keys)) | tmux's vim-aware `ctrl+h/j/k/l` |
| `ctrl+w` | Close the pane: a browser block's tab first; terminals keep the key ([pane-keys](#pane-keys)) | — |

`ctrl+c` stays the program's: Tern's copy would take it even without a selection, so `ctrl+c` would never interrupt. Copy with `ctrl+shift+c`. `shift+enter` is not bound: Ghostty's CSI-u binding exists for tmux. If an agent submits on Shift+Enter, add `"shift+enter": "text:\\x1b[13;2u"`.

## pane-keys

`plugins/pane-keys/` is a Tern plugin (`window.luau`) whose commands the `ctrl+h/j/k/l` and `ctrl+w` keybinds run, the Tern half of [tmux's](tmux.md) vim-aware navigation.

| Focused pane | `ctrl+h/j/k/l` | `ctrl+w` |
| --- | --- | --- |
| A terminal running `vi`, `vim`, `nvim`, `fzf` or `tmux` | Sent to the program (its own splits) | Sent to the program |
| Any other terminal (a shell) | Focus the neighboring pane | Sent to the program (delete word) |
| omp (an agent pane) and Tern's own blocks | Focus the neighboring pane | Close the pane |

omp therefore loses these chords' editing meanings (`ctrl+h` backspace, `ctrl+j` new line, `ctrl+k` kill to line end, `ctrl+w` delete word, `ctrl+l` live voice), and code views lose `ctrl+j` (join lines) and `ctrl+l` (select line). Neovim moves between its own splits but cannot move on into the next Tern pane at its edge: smart-splits.nvim knows tmux, not Tern.
