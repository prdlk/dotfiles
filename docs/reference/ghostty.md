# Ghostty

Ghostty as a tmux-only terminal: every window attaches to tmux, and modifier chords (`ctrl+shift` on Linux, `super`/cmd on macOS) drive tmux.

Ghostty is only a [tmux](tmux.md) client. tmux owns tabs (windows), splits (panes), sessions, and persistence. Ghostty draws the text and handles the clipboard and font size. On Omarchy it is the default terminal (the desktop layer's [Fonts and default apps](https://prad.codes/os/envfiles/src/branch/main/docs/fonts-and-apps.md)).

| | |
| --- | --- |
| Source | `dot_config/ghostty/`: `config`, `keybinds-linux`, `keybinds-macos`, `macos`, `shaders/gloss.glsl`, `themes/`; windows: [`ghostty-tmux`](scripts.md#ghostty-tmux), ssh windows: [`ghostty-ssh`](scripts.md#ghostty-ssh), both in `dot_local/bin/` |
| Target | `~/.config/ghostty/` |
| Install | macOS: the `ghostty` cask in `.chezmoidata/packages.yaml`. Arch: the Omarchy desktop layer installs `ghostty`, and `gst-plugins-base` and `yaru-sound-theme` for the bell. Ubuntu: not installed |

`~/.config/ghostty` holds symlinks into `dot_config/ghostty` (symlink mode); edit in place and commit here. Nearly every keybinding sends a tmux prefix chord bound in `dot_config/tmux/tmux.conf`, so a chord change touches both.

`config` holds every setting and the chords both OSes share. Two `config-file = ?~/.config/ghostty/keybinds-…` lines load the per-OS chords, and a third loads `macos`, the macOS-only settings that replace `config`'s (font size, window frame); `.chezmoiignore.tmpl` applies `keybinds-macos` and `macos` only on macOS and `keybinds-linux` only elsewhere, and the leading `?` skips the missing ones.

`config` ends with `theme = hazy-peak` followed by `config-file = ?~/.local/state/omarchy/current/theme/ghostty.conf`. On Omarchy, that file holds the active theme's colors, generated from its `colors.toml`. Explicit colors override a theme's, so Ghostty follows every Omarchy theme switch: cyberdream, Hazy Peak, or any other. `omarchy-restart-terminal` sends `SIGUSR2`, which reloads the config in open windows. Elsewhere the file is missing and Hazy Peak stays. The generated palette is the same one Omarchy sends into tmux panes, so new and existing panes agree.

## Options

| Option | Value |
| --- | --- |
| `font-family` / `font-size` | `OpenMono Condensed` / `12`; `font-style*` pick the `Condensed Light` (regular, italic) and `Condensed SemiBold` (bold, bold italic) faces. macOS (`macos`): `VictorMono Nerd Font Mono` / `14`, its default styles (Regular, Bold, cursive italics). Nerd Font icons come from Ghostty's built-in Symbols Nerd Font fallback |
| `adjust-cell-height` | `15%` (line height) |
| `background-opacity` / `background-blur` | `0.85` / `true` |
| `custom-shader` | `shaders/gloss.glsl`: a faint top-left sheen and a rim highlight on the glass; `custom-shader-animation = false` |
| `window-decoration` | `false`; `gtk-titlebar = false`. macOS (`macos`): `auto` with `macos-titlebar-style = hidden`, so windows keep the native frame, rounded corners and shadow without a titlebar or traffic lights (`none` would square the corners) |
| `window-padding-x/y` | `8` / `6`, `window-padding-balance = true` |
| `cursor-style` | `underline`, blinking |
| `scrollback-limit` | `3023` (tmux keeps the real scrollback: `history-limit 50000`) |
| `mouse-hide-while-typing` | `true` |
| `copy-on-select` / `selection-clear-on-copy` | `primary` (Linux: a selection goes to the primary selection, which a middle-click pastes in any app; no effect on macOS) / `true` |
| `confirm-close-surface` | `false` |
| `link-url` / `link-previews` | `true` / `true`. Under tmux (`mouse on`) tmux receives the click, so open links with `ctrl+shift+click`; tmux opens OSC 8 links on a plain `ctrl+click` |
| `app-notifications` | `no-clipboard-copy,no-config-reload` |
| `bell-features` | `system,audio,attention,title,no-border`: `system` plays the macOS alert sound, `audio` plays `bell-audio-path` (`/usr/share/sounds/Yaru/stereo/bell.oga`, from `yaru-sound-theme`) at `bell-audio-volume = 1.0` on Linux. GTK plays that file through GStreamer, which needs `gst-plugins-base` for Ogg/Vorbis; without it the bell is silent. omp rings the bell when it needs you; tmux passes a pane's bell on (`bell-action any`) |
| `quit-after-last-window-closed` | `false`, delay `5m` |
| `command` | `shell:$HOME/.local/bin/ghostty-tmux` (see [Sessions](#sessions)) |
| `shell-integration` | `detect`, features `cursor,sudo,title,no-cursor` |
| `gtk-single-instance` | `true` |

## Sessions

Every Ghostty window gets its own tmux session; no two windows mirror the same one. [`ghostty-tmux`](scripts.md#ghostty-tmux) runs for each new window:

1. If a detached session exists (left by a closed window, or restored by continuum after a reboot), it attaches to the oldest one, by session id. `pj-palette`'s background omp sessions (`@pj_task` set, named `<session>:omp`) are never reclaimed.
2. Otherwise it starts a new session.

Ghostty started from the desktop or the macOS Dock runs no shell init (on macOS its `PATH` is `/usr/bin:/bin:/usr/sbin:/sbin`). So before anything else, the script puts Homebrew's `bin` and `sbin` (`/opt/homebrew`, or `/usr/local` on Intel Macs), mise's shims and `~/.cargo/bin` on `PATH`. It then runs the `tmux` that `command -v tmux` finds there: `/usr/bin/tmux` on Arch, Homebrew's on macOS, mise's shim on Ubuntu. If there is no tmux, it prints the `PATH` it searched and opens the login shell instead. The tmux server inherits that `PATH`, so the tools tmux plugins shell out to (bun for the palette, fzf, zoxide) are found too.

The window title is the tmux session name (`set-titles-string '#S'`), so the compositor's window groups list one entry per session. tmux's tab bar reads its colors from `@tab-*` options, which the active Omarchy theme sets (see [tmux](tmux.md#status-line)).

Closing a window only detaches its session; the shells keep running in the tmux server. In tmux, `detach-on-destroy no-detached` means killing a session moves the window to a *detached* session, or closes the window if there is none, so it never lands on another window's session. Across reboots, tmux-continuum saves every 10 minutes. The first Ghostty window starts the server, and that triggers continuum's restore. See [tmux](tmux.md#persistence).

## ssh windows

[`ghostty-ssh HOST [SESSION]`](scripts.md#ghostty-ssh) opens a Ghostty window on another machine. On Omarchy, `SUPER + SHIFT + G` / `SUPER + SHIFT + D` (the desktop layer's Hyprland binds) run `ghostty-ssh goliath` / `ghostty-ssh david`; the Sessions palette runs it for an ssh host. It writes `~/.cache/ghostty-ssh/<host>.conf` (rewritten on every launch) and runs `ghostty --config-file=` that file (`open -na Ghostty --args …` on macOS). Ghostty reads `config` first and the generated file after it, so the window has the same font, opacity and keys, and only these differ:

| Option | Value |
| --- | --- |
| `command` | `~/.local/bin/ssh-tmux HOST SESSION`: [`ssh-tmux`](scripts.md#ssh-tmux), attaching to the host's tmux session (default `main`) or creating it. Closing the window detaches; the next one resumes it |
| `title` | the host |
| `background` | the host's glass from [`host-accent`](scripts.md#host-accent): its accent mixed 14% into Hazy Peak's background `#1f1f1f`, so the glass (same `background-opacity` and blur) carries the host's tint (goliath: `#3e3528`, from orange `#ffbd5e`). It overrides the Omarchy theme's background, which the main config loads |
| `class` | `com.mitchellh.ghostty.ssh_<host>`: the desktop's terminal window rules match it, and Ghostty's single instance keys on it, so each host runs as an instance of its own and opening the same host again gives another window on it |

A tmux server started over ssh takes the same accent for its tabs ([tmux](tmux.md#status-line)), so a remote window never passes for a local one.

## Keybindings

`keybind = clear` comes first and drops every Ghostty default: tabs, splits, `alt+N` goto_tab, `ctrl+alt+arrow` goto_split, and on macOS the cmd menu shortcuts. Those chords then reach tmux, which binds `alt+1…9` and `ctrl+alt+arrows` itself. `ctrl+h/j/k/l` also pass straight through to tmux's vim-aware pane navigation, which hands off to and from nvim's splits (see [tmux](tmux.md#key-bindings)).

Shared by both OSes (`config`):

| Key | Action |
| --- | --- |
| `ctrl+c` / `ctrl+v` | Copy / paste, `performable:` only: `ctrl+c` copies while Ghostty holds a selection (`selection-clear-on-copy` drops it after), else sends SIGINT; `ctrl+v` pastes while the clipboard holds text, else sends `^V` |
| `ctrl+plus` / `ctrl+minus` / `ctrl+zero` | Font size +1 / -1 / reset; with `alt` added, in every window |
| `super+n` / `super+shift+enter` | New Ghostty window (macOS: `super+n` is replaced, see below). On Hyprland and Umbriel the compositor takes `super+shift+enter` globally: a new window on the focused workspace, the first one on workspace 2 (desktop layer `hypr/bindings.lua`, Umbriel `umbriel-ghostty`) |
| `shift+enter` | Sends `ESC[13;2u` (CSI-u Shift+Enter), which tmux passes through to the pane, so coding agents such as omp and Claude Code insert a newline instead of submitting. Not `\n`: that is `ctrl+j`, tmux's pane-down key |
| `ctrl+space` | Sends NUL (tmux `C-Space`): opens the [tmux command palette](tmux.md#command-palette) |
| `ctrl+backspace` | `prefix E`: tmux-expose |
| `ctrl+tab` / `ctrl+page_down` | `prefix n`: next window |
| `ctrl+page_up` | `prefix p`: previous window |
| `super+enter` | `prefix o`: Sessions palette (macOS: replaced, see below) |

The modifier chords: `keybinds-linux` binds each as `ctrl+shift+KEY`, `keybinds-macos` as `super+KEY` (cmd+KEY), so on macOS cmd+c/v copy and paste, cmd+t opens a tab, cmd+w (and cmd+q) closes it and cmd+alt+q quits Ghostty. Each sends tmux's prefix, `ctrl+b` (`\x02`), followed by a key.

| Linux | macOS | Sends | Action |
| --- | --- | --- | --- |
| `ctrl+shift+c` / `ctrl+shift+v` | `super+c` / `super+v` | — | Copy / paste |
| `ctrl+shift+.` | `super+.` | — | Reload Ghostty config |
| `ctrl+shift+t` | `super+t` | `prefix c` | New window (tab) in pane cwd |
| `ctrl+shift+p` / `ctrl+shift+space` | `super+p` / `super+space` | `prefix t` | Project Tasks palette (pj: install, dev, sync, make, every project task) |
| `ctrl+shift+backspace` | `super+backspace` | `prefix E` | [tmux-expose](tmux.md#key-bindings): live thumbnails of every session; the chord again closes it |
| `ctrl+shift+f` | `super+f` | `prefix y` | Yazi in a new window, pane cwd |
| `ctrl+shift+e` | `super+e` | `prefix f` | [fff](scripts.md#fff) file finder popup: nvim opens the pick, an agent gets `@path`, a shell the path |
| `ctrl+shift+g` | `super+g` | `prefix g` | Lazygit in a full-width popup below the tab bar, pane cwd |
| `ctrl+shift+w` | `super+w` / `super+q` | `prefix k` | Kill window (close tab) |
| `ctrl+shift+r` | `super+r` | `prefix r` | Rename window |
| `ctrl+shift+right` / `ctrl+shift+k` | `super+right` / `super+k` | `prefix n` | Next window |
| `ctrl+shift+tab` / `ctrl+shift+left` / `ctrl+shift+h` | `super+tab` / `super+left` / `super+h` | `prefix p` | Previous window |
| `ctrl+shift+l` | `super+l` | `prefix v` | Split right |
| `ctrl+shift+j` | `super+j` | `prefix h` | Split below |
| `ctrl+shift+o` | `super+o` | `prefix o` | Sessions palette: running sessions only; a typed name opens a session, ghq repo, zoxide directory or ssh host |
| `ctrl+shift+x` | `super+x` | `prefix x` | Kill pane |
| `ctrl+shift+enter` / `ctrl+shift+z` | `super+enter` / `super+z` | `prefix z` | Zoom pane |
| `ctrl+shift+page_up` | `super+page_up` | `prefix [` | Copy mode |
| `ctrl+shift+/` | `super+/` | `prefix ?` | Keybinding help popup |
| `ctrl+shift+alt+,` | `super+alt+,` | `prefix q` | Reload tmux config |
| `ctrl+shift+y` | `super+y` | `prefix Y` | Copy the last shell command's output |
| `ctrl+shift+n` | `super+n` | `prefix C` | New session |
| `ctrl+shift+a` | `super+a` | `prefix S` | [workmux](workmux.md) dashboard in a new tab; the session/window tree stays on `prefix s`. The [Workmux palette](scripts.md#workmux-palette) has no chord: `prefix w` |
| `ctrl+shift+s` | `super+s` | `prefix W` | Toggle workmux's agent sidebar on the left |
| `ctrl+shift+q` | — | `prefix d` | Detach (closes the Ghostty window; the session lives on) |
| — | `super+alt+q` | — | Quit Ghostty (every session lives on in tmux) |

The per-OS file loads after `config`, so on macOS two of its chords replace shared ones: `super+n` (new session instead of a new Ghostty window, which stays on `super+shift+enter`) and `super+enter` (zoom instead of the Sessions palette, which stays on `super+o`). macOS keeps `super+tab` (app switcher) and `super+space` (Spotlight) for itself unless they are freed in System Settings.

## Themes

| Theme | Notes |
| --- | --- |
| `cherry-blossom` | Static copy of the `CherryBlossom` palette (background `#222120`, foreground `#dcc1b7`, salmon cursor `#cf716f`). Not selected; set `theme = cherry-blossom` to use it. |
| `hazy-peak` | Selected as the base. [Hazy Peak](https://github.com/prdlk/omarchy-hazy-peak)'s `colors.toml` rendered as Omarchy renders it: background `#1f1f1f`, text `#cccccc`, every hue a grey step but red `#c67777`. On Omarchy, the active theme's generated colors override it. |
| `cyberdream` | Not selected; set `theme = cyberdream` to use it. Upstream `extras/ghostty/cyberdream` from [cyberdream.nvim](https://github.com/scottmckendry/cyberdream.nvim). |
| `ii-auto` | Auto-generated by the ii wallpaper theming system; not meant to be edited. |
| `koda-dark` / `koda-light` | Koda palettes with `bold-is-bright = true`. |
