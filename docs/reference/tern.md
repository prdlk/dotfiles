# Tern

[Tern](https://stencil.so/tern), Stencil's terminal, set up to look and type like [Ghostty](ghostty.md). Unlike Ghostty it runs no tmux: Tern's own tabs, splits and session daemon take tmux's place, so the chords that send tmux prefix keys in Ghostty run the matching Tern action here.

| | |
| --- | --- |
| Source | `dot_config/tern/`: `settings.json`, `themes/hazy-peak.json`, `themes/cyberdream.json`, `plugins/pane-keys/`, `plugins/files-focus/`, `hosts`, `known_hosts`. macOS: `private_Library/private_Application Support/private_Tern/`, one `symlink_<name>.tmpl` per file above, linking to it in `dot_config/tern` |
| Target | Linux: `~/.config/tern/`. macOS: `~/Library/Application Support/Tern/`, Tern's config directory there (`~/.config/tern` is ignored on macOS) |
| Install | Tern's own installer (`~/.local/bin/tern`); not in `.chezmoidata/packages.yaml` |

`settings.json` and the theme are symlinks into the repo (symlink mode on Linux, `symlink_` entries on macOS), so edits made in Settings write here. A file added to `dot_config/tern` needs its own `symlink_<name>.tmpl` under `private_Library/private_Application Support/private_Tern/` to reach macOS. Tern keeps window sizes and other per-device state in `state.json` (`~/.local/state/tern/` on Linux, `~/Library/Application Support/Tern/` on macOS), not in `settings.json`. After editing the file by hand, run **Reload settings** (`ctrl+shift+.`).

## Options

What each setting matches in Ghostty's `config`:

| Setting | Value | Ghostty |
| --- | --- | --- |
| `theme` / `theme_dark` | `Dark` / `hazy-peak` | The Omarchy theme Ghostty takes from `~/.local/state/omarchy/current/theme/ghostty.conf`. See [Themes](#themes) |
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

`color_adjustments` stays unset: the theme carries Hazy Peak's own greys, so no brightness, luminance or warmth shift is laid over the whole window.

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
| `ctrl+shift+f` | Focus Files: shows the pane with the keyboard in the tree; pressed in the tree, back to the block. Hide the pane with **Show/hide files** in the palette | `prefix y` (yazi) |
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
| `ctrl+shift+a` | New agent block: omp (`agent_command`), split beside the focused block. **Show running tabs** keeps Tern's `ctrl+alt+shift+d` | `prefix S` (workmux dashboard) |
| `ctrl+shift+s` | Show/hide sidebar | `prefix W` (workmux sidebar) |
| `ctrl+shift+q` | Unbound, passed to the program (Tern would close the tab) | `prefix d` (detach) |
| `ctrl+h` / `ctrl+j` / `ctrl+k` / `ctrl+l` | Focus the pane left / down / up / right, vim-aware ([pane-keys](#pane-keys)) | tmux's vim-aware `ctrl+h/j/k/l` |
| `ctrl+w` | Close the pane: a browser block's tab first; terminals keep the key ([pane-keys](#pane-keys)) | — |

`ctrl+c` stays the program's: Tern's copy would take it even without a selection, so `ctrl+c` would never interrupt. Copy with `ctrl+shift+c`. `shift+enter` is not bound: Ghostty's CSI-u binding exists for tmux. If an agent submits on Shift+Enter, add `"shift+enter": "text:\\x1b[13;2u"`.

## Themes

`themes/hazy-peak.json` is an omp-format theme of Omarchy's Hazy Peak, so a Tern window, its shells and its omp chats look as Ghostty, tmux and omp do under that Omarchy theme:

| Part | Hazy Peak value | Matches |
| --- | --- | --- |
| `terminal.background` / `foreground` / `cursor` | `#1f1f1f` / `#cccccc` / `#eeeeee` | Ghostty's `background`, `foreground`, `cursor-color` |
| `terminal.ansi` | `colors.toml`'s palette: `#1f1f1f`, red `#c67777`, greys `#aaaaaa` … `#eeeeee` | Ghostty's `palette = 0` … `15`, so the Starship prompt's ANSI names resolve the same |
| `terminal.chrome` | The background, `#1f1f1f` | tmux's status line (`@tab-bg`), which sits flush with the panes |
| `terminal.widget` | `lighter_background`, `#2b2b2b` | Omarchy's second surface |
| `vars` / `colors` | The tokens of `~/.omp/agent/themes/omarchy.json` | omp's chat, status line and syntax colors |

The `vars` and `colors` are copied from `dot_omp/private_agent/themes/omarchy.json` (Hazy Peak rendered from `~/.config/omarchy/themed/omp.json.tpl`). After changing that template, regenerate them:

```sh
jq --indent 2 '.name = "hazy-peak" | del(."$schema") | .vars.lighterBackground = "#2b2b2b"
  | .terminal = {background: "background", foreground: "foreground", chrome: "background",
      widget: "lighterBackground", cursor: "color15", ansi: [range(0;16) | "color\(.)"]}' \
  dot_omp/private_agent/themes/omarchy.json > dot_config/tern/themes/hazy-peak.json
```

Tern does not follow an Omarchy theme switch: after `omarchy theme set`, pick another theme in Tern (`ctrl+shift+m`). `themes/cyberdream.json` (`tern themes import` of `dot_config/ghostty/themes/cyberdream`) stays available there.

## files-focus

`plugins/files-focus/` (`window.luau`) gives the keyboard to a file opened from the Files pane. Tern opens the file block but leaves the keys in the tree; the plugin's `tern.route.open` handler lets Tern's own open run, then runs **Focus Files** once, 120 ms later, which hands the keys from the tree to the focused block, the new file block.

| In the Files pane | Result |
| --- | --- |
| Click a file | Glimpse card, keys stay in the tree (↑/↓ step through files) |
| Enter, double-click, the row menu's open | File block opens, keys go to the editor (Vim mode) |
| Enter on a folder | Folder opens in the tree, keys stay there |

The delay outlasts a double-click: its last mouse-up hands the keys back to the tree after the open.

## pane-keys

`plugins/pane-keys/` is a Tern plugin (`window.luau`) whose commands the `ctrl+h/j/k/l` and `ctrl+w` keybinds run, the Tern half of [tmux's](tmux.md) vim-aware navigation.

| Focused pane | `ctrl+h/j/k/l` | `ctrl+w` |
| --- | --- | --- |
| A terminal running `vi`, `vim`, `nvim`, `fzf` or `tmux` | Sent to the program (its own splits) | Sent to the program |
| Any other terminal (a shell) | Focus the neighboring pane | Sent to the program (delete word) |
| omp (an agent pane) and Tern's own blocks | Focus the neighboring pane | Close the pane |

omp therefore loses these chords' editing meanings (`ctrl+h` backspace, `ctrl+j` new line, `ctrl+k` kill to line end, `ctrl+w` delete word, `ctrl+l` live voice), and code views lose `ctrl+j` (join lines) and `ctrl+l` (select line). Neovim moves between its own splits but cannot move on into the next Tern pane at its edge: smart-splits.nvim knows tmux, not Tern.
