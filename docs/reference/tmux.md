# tmux

The tmux config and the tmux command palette. For the design, see [tmux design](../explanation/tmux.md).

| | |
| --- | --- |
| Source | `dot_config/tmux/`: `tmux.conf`, `pane-styles.conf`, `tmux-nerd-font-window-name.yml`, `treemux_init.lua`, and the `executable_` scripts `login-shell.sh`, `popup-full.sh`, `popup-undim.sh`, `copy-last-output.sh`, `resurrect-omp.sh` |
| Palette source | `dot_config/tmux-palette/`: `commands.json`, `hidden.json`, `shortcuts.json`, `theme.json`, `palettes/*.json` |
| Target | `~/.config/tmux/`, `~/.config/tmux-palette/` |
| Plugins | `~/.config/tmux/plugins/` (tpm, treemux and tmux-palette-plugin are [externals](externals.md)) |
| Package | `tmux` (mise on Ubuntu) |

The plain files are symlinks. The `executable_` scripts are copies: after an edit in place, run `chezmoi re-add <file>`.

## Options

| Option | Value |
| --- | --- |
| Prefix | `ctrl+b`. `ctrl+space` opens the [command palette](#command-palette). |
| `default-command` | `~/.config/tmux/login-shell.sh`: the login shell from `getent passwd` (`dscl` on macOS; else `/bin/sh`), started with `-l`, exported as `$SHELL` |
| `default-shell` | `/bin/sh` (for `run-shell`, `if-shell`, `#()`, popups) |
| Server `PATH` | Adds `/opt/homebrew/{sbin,bin}`, `~/.local/share/mise/shims`, `~/.cargo/bin` to the global environment when they exist |
| `default-terminal` | `tmux-256color`; `RGB` for every terminal; `clipboard` and `hyperlinks` features; `extkeys` for xterm-kitty. Run `tmux kill-server` to apply a feature change. |
| `extended-keys` | `on`, format `csi-u` |
| `base-index`, `pane-base-index` | `1`; `renumber-windows on` |
| `status-position` | `top`; `status-interval 5` |
| `allow-passthrough`, `set-clipboard`, `mouse`, `focus-events` | `on` |
| `update-environment` | Adds `TERM` and `TERM_PROGRAM` |
| `mode-keys` | `vi` |
| `set-titles` | `on`, `#S` (the window title is the session name) |
| `automatic-rename-format` | `#{window_icon} #{s/^-//:pane_current_command}` |
| `history-limit` | `50000` |
| `detach-on-destroy` | `no-detached` |

No key binds `M-[`, because it breaks the terminal queries of yazi.

## Key bindings

`prefix ?` shows all bindings in a full-width popup (`omarchy-menu-tmux-keybindings` on Omarchy, else `tmux list-keys -N`). "Ghostty" is the `ctrl+shift` chord that sends the key.

| Key | Action |
| --- | --- |
| `prefix q` | Reload the config |
| `prefix /` | Copy mode, search up |
| `prefix Y` | Copy the output of the last shell command (from OSC 133 prompt marks) to the clipboard and a tmux buffer; Ghostty `ctrl+shift+y` |
| `F11` | Local prefix and keys off (key table `off`), for a nested remote tmux; the status bar turns grey. `F11` again: on. |
| `prefix o` | Sessions palette ([`tmux-sessions`](scripts.md#tmux-sessions)) |
| `prefix t` | Project Tasks palette ([`pj-palette`](scripts.md#pj-palette)) |
| `prefix w` | Workmux palette ([`workmux-palette`](scripts.md#workmux-palette)); `ctrl+s` in a workmux sidebar pane |
| `prefix S` | `workmux dashboard` in a new window; Ghostty `ctrl+shift+a`; `ctrl+g` in a sidebar pane |
| `prefix W` | Workmux agent sidebar on the left, toggle; Ghostty `ctrl+shift+s`. `ctrl+q` in a sidebar pane closes all sidebars (`workmux sidebar off`). |
| `prefix E` | tmux-expose (every session as a live thumbnail) in a full-width popup; Ghostty `ctrl+backspace`. `E` again closes it. Replaces `select-layout -E`. |
| `prefix a` | omp popup for this session, toggle (see [`pj-palette`](scripts.md#pj-palette)) |
| `prefix y` / `prefix e` / `prefix g` | yazi / Neovim / lazygit in a new window in the pane directory (Ghostty `ctrl+shift+f` / — / `ctrl+shift+g`) |
| `prefix Tab` / `prefix BSpace` | Treemux sidebar of this window, toggle; `BSpace` also focuses it (Ghostty `ctrl+shift+e`) |
| `prefix h` / `prefix v` | Split below / right, in the pane directory |
| `prefix x` | Kill pane |
| `M-Enter` / `M-S-Enter` / `M-Escape` | Split below / split right / kill pane |
| `C-h` / `C-j` / `C-k` / `C-l` | Focus pane, vim-aware (also in copy mode). Wraps at the edge. |
| `M-h` / `M-j` / `M-k` / `M-l` | Resize, vim-aware; else `resize-pane` by 3 |
| `C-M-arrows` / `C-M-S-arrows` | Focus pane / resize pane by 5 |
| `prefix C-l` | Send `C-l` |
| `prefix c` / `prefix k` / `prefix r` | New window / kill window / rename window |
| `M-1` … `M-9` | Window 1–9 |
| `M-Left` / `M-Right` | Previous / next window |
| `M-S-Left` / `M-S-Right` | Move window left / right |
| `prefix C` / `prefix K` / `prefix R` | New / kill / rename session |
| `prefix P` / `prefix N`, `M-Up` / `M-Down` | Previous / next session |
| `S-Enter` | Sends `ESC[13;2u` without change, so agents get a newline |
| `C-MouseDown1Pane` | Opens the OSC 8 hyperlink under the mouse with `xdg-open` |
| Copy mode `v` / `y` | Begin selection / copy and exit |
| `prefix C-s` / `prefix C-r` | resurrect save / restore |
| `prefix I` / `prefix U` | tpm install / update plugins |

Keys without `prefix` are in the root table.

## Status line

- Left: the session name in an accent pill. Then the window tabs: `<index> <icon> <name>`. Right: `COPY`, `PREFIX`, `ZOOM` flags and the hostname.
- The name is `#{pane_current_command}` without a leading `-`. The icon comes from `tmux-nerd-font-window-name.yml` (`show-name: false`, icon on the left, a fallback icon).
- A window with a workmux agent shows `#{@workmux_status}` after the label.

| Option | Use | cyberdream value |
| --- | --- | --- |
| `@tab-bg` | Window background, notch arrow, session pill text | `#16181a` |
| `@tab-fg` | Inactive tab text, other tmux-expose cards | muted |
| `@tab-active-bg` | Active tab plate (accent 20% into background) | `#243348` |
| `@tab-active-fg` | Active tab text, active pane border, popup border, selected card | `#5ea1ff` |
| `@tab-ok` | tmux-expose attached cards | green |
| `@popup-fg` | Popup text | |
| `@popup-dim-style` | Text of the window behind a popup | `fg=#7b8496` |

Load order: the cyberdream defaults, then `source-file -q ~/.local/state/omarchy/current/theme/tmux-colors.conf` (Omarchy), then `run-shell '~/.local/bin/host-accent --tmux'` (servers started over ssh).

## Panes

- `window-style` and `window-active-style` are `default` (`pane-styles.conf`). The active pane border is `@tab-active-fg`; others are `brightblack`.
- `window-pane-changed` and `client-resized` run `select-layout -E`. A window is skipped when a pane has one of these options:

| Pane option | Set by |
| --- | --- |
| `@treemux-nvim-addr` | The treemux sidebar |
| `@workmux_role` | The workmux agent sidebar |
| `@pane-fixed` | Palette **Neovim Split** (60%) and **Shell History** (25%), `pj-palette` task split (25%), the omp pane below nvim (33%) |

## Popups

Every popup (except tmux-palette's own) opens through `~/.config/tmux/popup-full.sh`: `display-popup -x 0 -y S -w 100% -h <client height minus status lines>`. `popup-style` is `bg=@tab-bg`; `popup-border-style` is `@tab-active-fg`, rounded. `command-alias[100]` makes `display-popup` dim the window behind it; `popup-undim.sh` removes the dim when the popup closes.

## Plugins

| Plugin | Settings |
| --- | --- |
| `tmux-plugins/tpm` | Plugin manager; `run '~/.config/tmux/plugins/tpm/tpm'` at the end of `tmux.conf` |
| `tmux-plugins/tmux-sensible` | Defaults |
| `joshmedeski/tmux-nerd-font-window-name` | `#{window_icon}` |
| `tmux-plugins/tmux-resurrect` | `@resurrect-dir $HOME/.local/share/tmux-resurrect`, `@resurrect-capture-pane-contents on`, `@resurrect-hook-post-save-layout` = `resurrect-omp.sh` |
| `tmux-plugins/tmux-continuum` | `@continuum-save-interval 10`, `@continuum-restore on` |
| `prdlk/tmux-palette-plugin` | `@palette-key C-Space`; needs Bun (`bun install` on first load) |
| `prdlk/treemux` | `@treemux-tree-client neo-tree`, `@treemux-tree-position right`, `@treemux-tree-width '15%'`, `@treemux-nvim-command "NVIM_APPNAME=nvim-treemux nvim -u $HOME/.config/tmux/treemux_init.lua"`, `@treemux-refresh-interval 0.02`, `@treemux-persistent off` |

[45-tmux-plugins](chezmoi-scripts.md#45-tmux-plugins) clones missing plugins on apply.

### Persistence

resurrect saves sessions, windows, panes, directories, pane contents and default programs to `~/.local/share/tmux-resurrect` (`last` is the newest). continuum saves every 10 minutes and restores the last save when the first tmux server starts. `resurrect-omp.sh` saves each treemux pane as `tmux kill-pane`, so restored tree panes close.

## Treemux sidebar

A Neo-tree file tree at the right edge, 15% of the window width, full height. One tree per window at most.

| Key (in the tree) | Action |
| --- | --- |
| `Enter` | Open in the nvim of the window; else split nvim off the shell pane at the git root (`@treemux-editor-position` / `-size`, default top 70%) |
| `t` | Open in the shell pane, no split |
| `-` / `_` | Send the quoted path to the shell pane with / without Enter (`N-`: pane N) |
| `ctrl+_` | Copy the path to a tmux buffer |
| `Q`, `q`, `ctrl+q`, `ZZ`, `alt+q` | Close the tree |
| `ctrl+e` | Back to the editor (in nvim, `ctrl+e` focuses or opens the tree) |
| `h` / `l`, `O`, `Y`, `<C-j>` / `<C-k>` | Collapse / expand, open with the system app, copy path, fuzzy finder move |
| Editor mappings | Normal-mode mappings of `~/.config/nvim/lua/plugins/astrocore.lua`, the `<C-…>` / `<Leader>…` chords of the editor plugin specs, and `<Leader>u`, run in the editor nvim over RPC |

Not forwarded: `F`, `J`, `K`, `vv`, `<C-p>`, `<C-c>`, `H`/`L`, `<Tab>`, `T` (top of tree).

The tree nvim runs `treemux_init.lua` under `NVIM_APPNAME=nvim-treemux` (state in `~/.local/share/nvim-treemux`). Shared plugins are pinned to the editor's `lazy-lock.json`. After `:Lazy update` in the editor, run `:Lazy sync` in the tree. `~/.local/share/tmux/treemux/directory_widths.txt` is a symlink to `/dev/null`.

## Command palette

`ctrl+space` opens tmux-palette.

| File | Contents |
| --- | --- |
| `commands.json` | Main items (below) |
| `palettes/tasks.json` | **Project Tasks** (`prefix t`, Ghostty `ctrl+shift+p` / `ctrl+shift+space`), from [`pj-palette`](scripts.md#pj-palette) |
| `palettes/omp.json` | **omp**, from `pj-palette --omp` |
| `palettes/workmux.json` | **Workmux** (`prefix w`), from [`workmux-palette`](scripts.md#workmux-palette) |
| `palettes/sessions.json` | **Sessions** (`prefix o`, Ghostty `super+enter` or `ctrl+shift+o`): running sessions only; typed text opens a session, ghq repo, zoxide directory or ssh host, and <kbd>Tab</kbd> completes it. From [`tmux-sessions`](scripts.md#tmux-sessions) |
| `hidden.json` | Hides **Switch Theme...** |
| `shortcuts.json` | Ghostty chords next to built-in items |
| `theme.json` | cyberdream colors. Ignored on Omarchy; the desktop layer links it to the active theme. |

| Item | Aliases | Action |
| --- | --- | --- |
| Lazygit | `lg` | New window in the pane directory |
| Yazi | `fm` | New window in the pane directory |
| btop | `top`, `htop` | Full-width popup |
| Lazydocker | `dd` | Full-width popup in the pane directory |
| Pickers | `pick`, `fzf` | `PICK_HEIGHT=100% pick` in a new window |
| Neovim Split | `nv` | nvim to the left, 60%, `@pane-fixed` |
| omp | `agent`, `ai` | The omp palette |
| Workmux | `wm`, `worktree` | The Workmux palette |
| Shell History (atuin) | `hist` | `atuin-pick` in a 25% split below, `@pane-fixed` |
| Project Tasks | `pj`, `run` | The tasks palette |
| Sessions | `sx` | The sessions palette |
| Save Sessions | `ss` | resurrect save |
| Restore Sessions | | resurrect restore |

To add an item, see [Customize tmux](../how-to/customize-tmux.md#add-a-palette-item).
