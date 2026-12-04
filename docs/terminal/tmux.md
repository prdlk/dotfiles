# tmux

tmux prefix, bindings, kitty-style window tabs with Nerd Font icons, and resurrect/continuum persistence.

Terminal multiplexer. [Ghostty](ghostty.md) runs nothing but tmux, and Ghostty's `ctrl+shift` chords are tmux bindings. tmux is also used through the kitty tmux host and remotely on goliath.

| | |
| --- | --- |
| Source | `dot_config/tmux/` in this repo: `tmux.conf`, `tmux-nerd-font-window-name.yml`, `treemux_init.lua`, `popup-undim.sh`, `popup-full.sh` |
| Palette source | `dot_config/tmux-palette/`: `commands.json`, `hidden.json`, `shortcuts.json`, `theme.json`, `palettes/*.json` |
| Target | `~/.config/tmux/` and `~/.config/tmux-palette/` |
| Install | `tmux` in `.chezmoidata/packages.yaml` (pacman, Homebrew; mise on Ubuntu, whose apt tmux 3.4 is too old for `tmux.conf`) |

tmux and tmux-palette are plain files in this repo, not externals. chezmoi symlinks them into `~/.config` (symlink mode; `popup-undim.sh` and `popup-full.sh` are `executable_` and so are real files), so edit them in place or in the source tree and commit here. After editing an `executable_` script in place, run `chezmoi re-add` on it. tpm is the only external: a `git-repo` in `.chezmoiexternal.toml`, cloned to `~/.config/tmux/plugins/tpm` when missing. `tmux.conf` ends with `run '~/.config/tmux/plugins/tpm/tpm'`. Plugins installed by tpm (`prefix I`) land next to it; chezmoi ignores `plugins/` (apart from tpm), so they are never committed. The [palette](#command-palette) config is the `tmux-palette` directory.

## Options

The prefix is `ctrl+b` (the byte Ghostty's `ctrl+shift` chords send). `ctrl+space` is not a prefix: it opens the [command palette](#command-palette).

| Option | Value |
| --- | --- |
| `default-command` | `fish -l`, or the login shell (`$SHELL -l`) where fish is missing (picked by `if-shell` at config load). It must stay one plain command: tmux-resurrect restores a pane as `cat <contents>; exec <default-command>`, and a compound line (`a && exec b`) made `exec` run `a` in place of the shell, so every restored pane exited and the server with it. `default-shell` is `/bin/sh`, so `run-shell`, `if-shell`, `#()` jobs, popups and `split-window` commands run under a POSIX shell. Left to the login shell (fish), each of those paid `fish -c`'s ~55 ms config load and could not parse the sh syntax they are written in |
| `default-terminal` | `tmux-256color`; `RGB` override for every terminal; `clipboard` and `hyperlinks` (OSC 8) features; `extkeys` for xterm-kitty. Features apply after `tmux kill-server` |
| `extended-keys` | `on`, format `csi-u` |
| `base-index` / `pane-base-index` | `1` / `1`; `renumber-windows on` |
| `status-position` | `top`, `status-interval 5` |
| `allow-passthrough` / `set-clipboard` / `mouse` / `focus-events` | `on` |
| `update-environment` | `TERM` and `TERM_PROGRAM` appended, so programs see the outer terminal (Ghostty/kitty) |
| `mode-keys` | `vi` |
| `set-titles` | `on`, `#S`: the terminal window title is the session name, so compositor window groups list sessions (one per Ghostty window) instead of `host:window` |
| `automatic-rename-format` | `#{window_icon} #{s/^-//:pane_current_command}`: Nerd Font icon, then the program running in the active pane (see [Tab labels](#tab-labels)) |
| `history-limit` | `50000` |
| `detach-on-destroy` | `no-detached` (killing a session switches only to a detached session, else detaches, so a Ghostty window never lands on another window's session) |

These settings are what [yazi](../tools/yazi.md) needs inside tmux. `allow-passthrough` carries image previews through to the terminal, `set-clipboard` copies paths via OSC 52, and the two environment variables let yazi detect the outer terminal's graphics support. Nothing binds `M-[`: tmux would read the `ESC [` that starts yazi's terminal-query replies as that key and break yazi's capability detection.

## Keybindings

`prefix ?` opens all of them in a [full-width popup](#popups): `omarchy-menu-tmux-keybindings` on Omarchy machines, `tmux list-keys -N` everywhere else.

| Key | Action |
| --- | --- |
| `prefix q` | Reload config |
| `prefix /` | Copy mode, then search upward |
| `F11` | Nested tmux (ssh into a host running tmux): turns the local prefix and key bindings off (key table `off`), so every key, `ctrl+b` included, reaches the remote tmux; the status bar turns gray on black and copy mode is left. `F11` again turns them back on |
| `prefix o` | Sessions palette ([`tmux-sessions`](../shell/scripts.md#tmux-sessions)): fuzzy-find the other sessions, every window of every session, zoxide's and `~/.config`'s directories, and Rename/Kill items per session. Typed text that is not a session starts one by that name in its zoxide match |
| `prefix E` | [tmux-expose](https://github.com/cesarferreira/tmux.expose) (cargo crate `tmux-expose`) in a [full-width popup](#popups), Ghostty `ctrl+backspace`: every session as a live, color-preserving thumbnail; arrows or click to select, typing fuzzy-filters, `Enter` switches, `Esc` closes. The popup gets `TMUX_EXPOSE_TOGGLE_KEY=E`, so pressing the chord again closes it unless you are typing a filter. Cards use the theme colors `@tab-active-fg` (selected), `@tab-ok` (attached) and `@tab-fg` (others); the binding goes through `run-shell -b` so tmux expands them when the key is pressed. Replaces tmux's `prefix E` (`select-layout -E`) |
| `prefix t` | Project Tasks palette ([`pj-palette`](../shell/scripts.md#pj-palette)): install/dev/sync/make/compose quick actions plus every `pj` task. One-off tasks run in a full-width bottom split (25% of the window); dev servers and `docker compose up` run in a new window `bg:<task>:<n>` (`bg:dev:1`) of this session, started without switching to it (`ctrl-c` there stops the task and closes the window), listed under Running to switch to |
| `prefix w` | Workmux palette ([`workmux-palette`](../shell/scripts.md#workmux-palette)), or `ctrl+s` in a workmux sidebar pane: tracked agents by status, the repo's worktrees with Close/Merge/Remove, new worktree from the typed branch or a prompt, dashboard, sidebar, last-done. Replaces tmux's `choose-tree`, which the Sessions palette covers. See [workmux](../tools/workmux.md) |
| `prefix S` | `workmux dashboard` (all agents) in a new tab (window) in the pane cwd, run with `exec`, so quitting it closes the tab; Ghostty `ctrl+shift+a`. tmux's session tree stays on `prefix s`. In a sidebar pane, `ctrl+q` (root table) runs `workmux sidebar off`, closing every sidebar without workmux's "Quit sidebar?" prompt (workmux reads `ctrl+q` as `q`, which prompts, and has no option to skip it); other panes get `ctrl+q` unchanged. In a sidebar pane, `ctrl+g` opens the same dashboard tab (the sidebar would read it as `g`, jump to top); other panes get `ctrl+g` unchanged (nvim's git prefix). `ctrl+s` there opens the Workmux palette (the sidebar would read it as `s`, fold the group); other panes get `ctrl+s` unchanged |
| `prefix W` | Toggle workmux's agent sidebar on the left (`workmux sidebar --position left`; treemux holds the right edge); Ghostty `ctrl+shift+s` |
| `prefix y` / `prefix e` | Yazi / Neovim in a new window in the pane cwd (Ghostty `ctrl+shift+f`; `prefix e` has no chord) |
| `prefix BSpace` / `prefix Tab` | Toggle this window's [treemux](#treemux-file-tree-sidebar) Neo-tree sidebar, and focus it / keep focus in the pane (Ghostty and kitty-tmux `ctrl+shift+e` send `prefix BSpace`) |
| `prefix g` | Lazygit in a [full-width popup](#popups) in the pane cwd (Ghostty `ctrl+shift+g`) |
| `prefix a` | omp in a background session `<session>:omp` (pane cwd), shown in a [full-width popup](#popups) titled with the session name and listed in the [omp palette](../shell/scripts.md#pj-palette) and under Running in the tasks palette. In the popup, `ctrl-c` hides it and `ctrl-q` quits omp. Inside any background-task popup, `prefix a` hides it too, so `prefix a` toggles omp (no Ghostty chord; `ctrl+shift+a` is the workmux dashboard) |
| `prefix h` / `prefix v` | Split below / right, pane cwd |
| `prefix x` | Kill pane |
| `S-Enter` (no prefix) | Sends `ESC[13;2u` to the pane unchanged. With `extended-keys on`, tmux would otherwise turn Shift+Enter into plain Enter for apps that never requested extended keys, and coding agents (omp, Claude Code) would submit instead of inserting a newline |
| `C-MouseDown1Pane` (ctrl+click) | Opens the OSC 8 hyperlink under the mouse (`#{mouse_hyperlink}`) with `xdg-open`; without one, the click goes to the pane. Plain-text URLs: `ctrl+shift+click`, handled by Ghostty |
| `M-Enter` / `M-S-Enter` / `M-Escape` (no prefix) | Split below / split right / kill pane |
| `C-h` / `C-j` / `C-k` / `C-l` (no prefix) | Vim-aware pane focus. In an nvim/vim/fzf pane (`@pane-is-vim`, set by smart-splits.nvim, or the pane's command), the key goes to nvim. nvim's `config.pane_nav` hands tmux to smart-splits, which moves between nvim splits and, at its outer edge, runs `tmux select-pane`. Elsewhere tmux moves directly; both wrap at the outer edge. Also bound in copy mode |
| `M-h` / `M-j` / `M-k` / `M-l` (no prefix) | Vim-aware resize. In an `@pane-is-vim` pane the key goes to smart-splits, which resizes nvim splits and, when nvim has no split on that axis, the tmux pane. Elsewhere `resize-pane` by 3, so shells and other programs never see these keys |
| `prefix C-l` | Send `C-l` (clear screen) |
| `C-M-arrows` / `C-M-S-arrows` (no prefix) | Focus pane / resize pane by 5 |
| `prefix c` / `prefix k` / `prefix r` | New window in pane cwd / kill window / rename window |
| `M-1` … `M-9` (no prefix) | Select window 1–9 |
| `M-Left` / `M-Right` (no prefix) | Previous / next window |
| `M-S-Left` / `M-S-Right` (no prefix) | Move window left / right |
| `prefix C` / `prefix K` / `prefix R` | New / kill / rename session |
| `prefix P` / `prefix N`, `M-Up` / `M-Down` | Previous / next session |
| Copy mode `v` / `y` | Begin selection / copy and exit |

## Window tabs

The status line copies kitty's tab bar (`tab_bar_style powerline`, `tab_powerline_style angled`). The current window is an accent-tinted plate with accent text. The other windows use `bg=default` and muted text, so the terminal's transparency shows through them, as with kitty's `tab_bar_background none`. That only works while every `window-status-*-style` stays `default`: inside a tab format, `bg=default` means that style's background, not the terminal's. `tmux.conf` therefore sets all of them explicitly, because a reload never clears a value a removed plugin left behind. As in kitty, a solid arrow leads into the current window and a thin one sits between two inactive windows. The arrow into the current window is a plain `U+E0B0` in `@tab-bg`, the window background. Ghostty draws that glyph as a built-in sprite that fills the whole cell even with `adjust-cell-height`. The session name is an accent pill on the far left (`status-justify left`); its arrow points straight into the first tab, so the pill and tabs read as one chain of arrows. The right side shows `COPY`/`PREFIX`/`ZOOM` flags and the hostname.

Colors are the user options `@tab-bg` (window background: the notch arrow and the session pill's text), `@tab-fg`, `@tab-active-bg`, `@tab-active-fg`, `@tab-ok` (tmux-expose's attached cards) and `@popup-fg`. `tmux.conf` sets them to cyberdream, the palette of machines without Omarchy. Then it runs `source-file -q ~/.local/state/omarchy/current/theme/tmux-colors.conf`, which Omarchy renders for the active theme from `~/.config/omarchy/themed/tmux-colors.conf.tpl` (in the [prdlk/omarchy](https://github.com/prdlk/omarchy) external). The `theme-set` hook `20-tmux-nvim` re-sources it on every switch, so the bar, popups and pane borders follow the theme without a reload. Active background = accent mixed 20% into background, the same derivation as the kitty tab bar. Cyberdream renders the defaults exactly (`#243348` from accent `#5ea1ff` over `#16181a`). Hazy Peak gets `#adadad` with `#333333` text over `#cccccc`.

### Panes

Panes have no style of their own: global `window-style` and `window-active-style` are `default` (`~/.config/tmux/pane-styles.conf`), so every pane shows the terminal's foreground and Ghostty's translucent background. Omarchy's theme switch sets both to the theme's opaque colors; the `20-tmux-nvim` hook re-sources the file afterwards. The active pane's border is `@tab-active-fg`, the others `brightblack`. The popup backdrop sets its window-level styles over these and unsets them when the popup closes.

Panes even out on their own: `window-pane-changed` (focus moved to another pane, by key or mouse) and `client-resized` run `select-layout -E`, which spreads the active pane and its neighbors evenly. A manual `resize-pane` lasts until the next focus change. Windows that hold a pane with a size of its own are skipped, read from pane options across the window (`#{P:…}` in `@pane-even-if`):

| Pane option | Set by |
| --- | --- |
| `@treemux-nvim-addr` | The treemux sidebar. Its anchor hook (`after-select-layout`) does not fire for a layout change made inside a hook, so an even layout would hand it columns |
| `@treemux-keep-width` | Neovim's omp pane (`omp-continue`, `<C-a><C-a>`), set in the same tmux command as the split or join; the [workmux](../tools/workmux.md) window's omp pane |
| `@workmux_role` | The workmux agent sidebar |
| `@pane-fixed` | The palette's **Neovim Split** (60%) and **Shell History** (25%), and `pj-palette`'s one-off task split (25%), each as `split-window … \; set -p @pane-fixed 1` |

Hooks run after the command list that triggered them, so a marker set in the same list as the split is in place before the hook looks.

### Popups

Every floating window (`prefix ?`, `prefix E`, `prefix S`, `prefix g`, `prefix a` and the other `pj-palette --bg` sessions, the tmux-palette tool items, and workmux-palette's dashboard and lifecycle popups) opens through `~/.config/tmux/popup-full.sh`, which passes its arguments on to `display-popup -x 0 -y S -w 100% -h <client height minus status lines>`: full width, the edge on the line next to the status bar, so the tab bar stays visible. The status line count comes from the client's session `status` option (`on` = 1, a number, or `off` = 0). display-popup does not expand formats in `-h`, so the script computes the height; bindings reach it through `run-shell -b` with the path as `#{q:pane_current_path}`. tmux-palette itself and its sub-palettes keep their own sizing.

Popups set `popup-style` to `bg=@tab-bg` and `popup-border-style` to `@tab-active-fg` on that background with rounded lines. The explicit background matters under Ghostty: `background-opacity` only applies to cells with the default background, so a default-bg popup shows the pane behind it through the blur.

While a popup is open, the text of the window behind it dims: every pane gets `@popup-dim-style` (`fg=#7b8496`, the muted tab color) as window-level `window-style` and `window-active-style`, and backgrounds stay as they are. Only text in the default color dims: tmux recolors default cells, so programs' own colors (nvim's syntax) keep theirs, and the `dim` attribute in `window-style` is ignored. tmux has no popup hooks, so `command-alias[100]` redefines `display-popup` to set those styles, start `~/.config/tmux/popup-undim.sh <window>` in the background, and run the real command with the caller's arguments (an alias does not re-expand itself, and it also catches the CLI `tmux display-popup` of tmux-palette, pj-palette and workmux-palette). The alias is the first thing in `tmux.conf`: a binding's commands are parsed when it is bound, so bindings defined before the alias would skip it. `popup-undim.sh` finds the popup's process (the tmux server's child on a pty no pane uses), waits for it to exit (a 50 ms poll), and unsets both styles, so the text returns as the popup disappears. `pane-focus-in` is not usable for this: under Ghostty tmux did not raise it when a popup closed.

### Tab labels

Each window reads `<index> <icon> <name>`. The name is the program running in the window's active pane, `#{pane_current_command}` (`omp`, `nvim`, `fish`, `lazygit`, `workmux`, …), with a login shell's leading `-` dropped. It shows no file names, repos or terminal titles. The icon comes from tmux-nerd-font-window-name, which looks up that same `#{pane_current_command}` in `tmux-nerd-font-window-name.yml`, so a name always has its icon (programs not listed there get the fallback icon). `automatic-rename` updates the name when the foreground program changes.

A window whose agent workmux tracks shows its status icon after the label (`#{@workmux_status}`: working, waiting, done; waiting and done clear when the window gets focus). workmux's own `status_format` is off so it does not rewrite these formats. See [workmux](../tools/workmux.md#agent-status).

## Plugins

Plugins live in `~/.config/tmux/plugins/`. A new machine gets them on `chezmoi apply`: tpm is an [external](../chezmoi/externals-and-ignore.md#chezmoiexternaltoml), and [45-tmux-plugins](../chezmoi/scripts.md#45-tmux-plugins) clones every other `@plugin` that is missing. `prefix I` and `prefix U` (tpm) still install and update by hand.

| Plugin | Settings |
| --- | --- |
| `tmux-plugins/tpm` | Plugin manager |
| `tmux-plugins/tmux-sensible` | Defaults |
| `joshmedeski/tmux-nerd-font-window-name` | Fills `#{window_icon}` from `tmux-nerd-font-window-name.yml` |
| `tmux-plugins/tmux-resurrect` | `@resurrect-dir $HOME/.local/share/tmux-resurrect`, `@resurrect-capture-pane-contents on` |
| `tmux-plugins/tmux-continuum` | `@continuum-save-interval 10`, `@continuum-restore on` |
| `prdlk/tmux-palette-plugin` | Fork of [eduwass/tmux-palette](https://github.com/eduwass/tmux-palette) that adds a custom palette `query` item (an item for the typed text, listed after the matches). `@palette-key C-Space` (root table, no prefix). Needs [Bun](https://bun.sh); tpm runs `bun install` on first load |
| `prdlk/treemux` | Fork of [kiyoon/treemux](https://github.com/kiyoon/treemux) whose sidebar is a full-height column at the window's left or right edge, see [below](#treemux-file-tree-sidebar). `@treemux-tree-client neo-tree`, `@treemux-tree-position right`, `@treemux-tree-width '10%'`, `@treemux-nvim-command "NVIM_APPNAME=nvim-treemux nvim -u $HOME/.config/tmux/treemux_init.lua"`, `@treemux-refresh-interval 0.02` |

### treemux (file tree sidebar)

[treemux](https://github.com/kiyoon/treemux) opens a Neo-tree file explorer in a pane 10% of the window wide (at most half the pane) at the window's right edge, spanning its full height; workmux's agent sidebar takes the left (`prefix W`). With nvim and omp beside it ([omp-continue](../shell/scripts.md), `<C-a><C-a>`), the window splits nvim 65%, omp 25%, tree 10%: omp's pane is split off at 25% of the window and keeps that width (`@treemux-keep-width`), so the tree's columns come out of nvim's. The [prdlk/treemux](https://github.com/prdlk/treemux) fork creates it with `split-window -hf` (`-hbf` for a left tree; upstream joins it beside the current pane, so it could land mid-window), and takes a width ending in `%`, with up to two decimals, as a share of the window's width (tmux itself takes only whole percentages, so the fork converts to columns). Its `scripts/anchor_sidebar.sh` runs from global hooks (`after-split-window`, `after-select-layout`, `after-kill-pane`, `pane-exited`, index 73) to move it back to the edge and to 10% of the window when a full-width split (pj-palette's task split), a new layout or a closing neighbour disturbs it; a manual `alt+h/l` resize lasts until the next such event. It is the only file tree: nvim has Neo-tree disabled. The tree's root is the pane's git root (else its cwd), and it follows the shell: a `cd` reveals the new directory, and leaving the root re-roots the tree. The width is the same for every root: treemux's per-root width memory (`~/.local/share/tmux/treemux/directory_widths.txt`) is a symlink to `/dev/null`, created by `tmux.conf`, since treemux has no option to turn it off. A config reload applies changed treemux options (position, width) to the trees opened afterwards; `prefix Tab` twice reopens the open ones.

The sidebar is per window (`@treemux-persistent off`): `prefix Tab` opens or closes this window's tree, leaving focus where it was; `prefix BSpace` (Ghostty / kitty-tmux `ctrl+shift+e`) does the same and moves focus into the tree. In the tree, `Q`, `q`, `ctrl+q`, `ZZ` or `alt+q` close it (from any buffer there, not only the tree). In nvim, `ctrl+e` focuses the window's tree, or opens one; in the tree, `ctrl+e` goes back to the editor. The tree follows the pane it was opened from and closes when that pane exits, so it never holds a window open alone. The fork also has a persistent mode (`@treemux-persistent on`, `scripts/persistent.sh`): a tree in every window of every session, on when the server starts, with `prefix Tab` and `Q` acting on all of them, and `@treemux-persistent-skip` (a tmux format) exempting windows.

In the tree, `Enter` opens a file in the nvim already running in the window. Otherwise it splits nvim off the shell's pane in the same window, at the project's git root, with treemux's `@treemux-editor-position` / `@treemux-editor-size` (defaults: top, 70%), and focuses it; later files from that window's tree open there too. `t` opens a file in the shell's pane without a split. `-` / `_` send the quoted absolute path under the cursor to the shell's pane with / without Enter (`N-` sends to pane N of the window instead), and `ctrl+_` copies it to a tmux buffer to paste with `prefix ]` ([tmux-send.nvim](https://github.com/kiyoon/tmux-send.nvim)). `ctrl+h/j/k/l` and `alt+h/j/k/l` leave and resize the sidebar like any nvim pane (smart-splits sets `@pane-is-vim`).

The editor's keymap works in the tree. At startup the tree reads every normal-mode mapping in `~/.config/nvim/lua/plugins/astrocore.lua`, the `<C-…>` / `<Leader>…` chords of the editor's plugin specs (such as `<C-g><C-d>` CodeDiff), and the `<Leader>u` toggle prefix. Each one focuses the window's editor nvim and types the same keys there over RPC, so `<Leader><Leader>`, `<C-f>…`, `<C-g>…`, `<C-r>`, `<C-a><C-a>` and the rest run the editor's own binding at full width. New editor mappings carry over on the next sidebar start. With no editor yet, the tree splits one off with `TREEMUX_EDITOR=1`, which makes the editor's `config.session` skip its session restore and file picker. Not forwarded: keys that act on the text under the editor's cursor (`F`, `J`, `K`, `vv`, `<C-p>`, `<C-c>`) and keys the tree uses itself (`H`/`L`, `<Tab>`; `T` goes to the top of the tree). The tree's own git and terminal keys (`<C-g>g/d/b/h`, `<C-t>l/./t`) and `<Leader>p` image preview also open in the editor. AstroNvim's Neo-tree keys from the editor's old tree are kept: `h`/`l` collapse or go to parent / expand or open, `O` opens with the system app, `Y` copies the path, name or URI, and `<C-j>`/`<C-k>` move in the fuzzy finder.

The sidebar's nvim runs `~/.config/tmux/treemux_init.lua` under `NVIM_APPNAME=nvim-treemux`, so its plugins, lockfile and state stay in `~/.local/share/nvim-treemux` and never touch the editor's `lazy-lock.json`. The init holds the whole Neo-tree setup (the editor no longer has one) and takes its filters from the editor's `config.ignore_patterns` (`~/.config/nvim/lua`, also used by the snacks pickers). Every plugin the editor also uses (smart-splits, snacks, cyberdream, koda, mini.icons, plenary, nui) is pinned to the editor's `lazy-lock.json` commit; after `:Lazy update` in the editor, run `:Lazy sync` in the tree. Sidebar-specific choices: the root node is shown, `follow_current_file` and netrw hijacking are off. treemux reveals the cwd and, when the cursor misses it, assumes the directory is filtered and turns hidden files on; a hidden root node always misses. `follow_current_file` chased the directory buffer treemux starts nvim on and overflowed the stack. The colorscheme follows the editor's `config.theme`: cyberdream (muted, transparent) on a dark desktop, `koda-light` on a light one (Omarchy's Hazy Peak). The `theme-set` hook's `set background=…` swaps open sidebars.

Speed: opening takes ~70 ms to the drawn tree in a project or `~` (a 5000-entry directory such as `/usr/lib`, ~300-500 ms), closing ~15 ms, and a `cd` in the shell shows in the tree within ~25-45 ms (`@treemux-refresh-interval 0.02` while the shell or tree is focused, ~0.3% CPU per focused sidebar; 2 s / 5 s otherwise). The fork's `toggle.sh` reads its arguments with one `read` and everything it decides on (pane width and directory, `@treemux-persistent`, the pane's registrations) from one `tmux` call, and checks the tmux version once at plugin load, not per toggle. The watcher reads the shell's cwd from `/proc` (`lsof` only where there is none), starts no process on an idle tick (inode comparison, `kill -0`, a `read -t` sleep, tmux asked for focus once a second), and moves the tree through `scripts/tree/follow.lua` over `nvim --server --remote-expr` (~2 ms) instead of upstream's Python/pynvim helpers (~60 ms each), so treemux needs neither pynvim nor `lsof`. A directory the tree already shows under the same root is only focused and expanded or collapsed, not re-navigated, so the watcher's first reveal no longer scans and redraws the whole tree a second time. In `treemux_init.lua`, the plain names in `config.ignore_patterns` go to neo-tree's hash lookups (`hide_by_name`, `never_show`), leaving only real globs as per-entry pattern tests, and file icons come from mini.icons by exact name or extension, with its per-name `vim.filetype.match()` fallback kept only for capitalised names, dotfiles and lower-case build files (`makefile`, `justfile`, …); binaries and versioned libraries get the default icon. smart-splits loads after the first paint. On the right, treemux drops `@treemux-tree-nvim-init-file`, so the `-u` init file is part of `@treemux-nvim-command`, which treemux pastes unquoted into a shell line (no spaces or commas in the path). The first toggle on a new machine installs the tree's plugins.

### Command palette

`ctrl+space` opens tmux-palette, a fuzzy command list in a popup. Its user config lives in `~/.config/tmux-palette/` (`dot_config/tmux-palette/` in this repo, symlinked; edit it in place and commit here):

| File | Contents |
| --- | --- |
| `commands.json` | The kitty launchers ported as palette items: **Lazygit** ([full-width popup](#popups) in the pane's cwd; kitty `ctrl+shift+g`), **Yazi** (new window; kitty `ctrl+shift+f`), **Neovim Split** (nvim in a split to the left, 60% of the pane; alias `nv`; kitty `ctrl+shift+e`), **Shell History (atuin)** (`atuin-pick` in a 25% split below; kitty `ctrl+shift+p`). Also **btop** (aliases `top`, `htop`), **Lazydocker** (pane's cwd; alias `dd`), **Portop** and **ytunnel** (pane's cwd), and **mandible** (runs [`mandible-pick`](../shell/scripts.md#mandible-pick); alias `man`), each in a full-width popup through `popup-full.sh` (`shell` actions, so the palette does not reopen when they close), **television** (`tv channels`, the [channel picker](../tools/television.md), in a new window in the pane's cwd; alias `tv`), **gitframe** (git diff viewer in a new window in the pane's cwd; alias `gf`), **omp** (opens the omp palette; aliases `agent`, `ai`), **Workmux** (opens the workmux palette; aliases `wm`, `worktree`), **Project Tasks** (opens the tasks palette), **Sessions** (opens the sessions palette; alias `sx`), **Save Sessions** (alias `ss`), and **Restore Sessions** (resurrect). Programs are started with `exec`, so the tab icon is the program's, not the shell's |
| `palettes/tasks.json` | The **Project Tasks** palette (`prefix t`, Ghostty `ctrl+shift+p` / `ctrl+shift+space`), fed by [`pj-palette`](../shell/scripts.md#pj-palette): running background tasks under Running, then `bun install`, `bun run dev`, `uv sync`, `uv run python`, `make`, `go run .`, `cargo run`, `docker compose up` as Quick items when the project has them, then every task `pj` finds, grouped by tool. One-off tasks run in a full-width split along the bottom (25% of the window) in their directory; `ctrl-c` stops a running task, and once it has exited, `enter` or `ctrl-c` closes the pane. Dev servers (`dev`/`start`/`serve`/`watch`/`preview` tasks) and `docker compose up` run in a new window `bg:<task>:<n>` (`bg:dev:1`, `bg:compose:1`) of the current session, created in the background so focus stays put; `ctrl-c` in it stops the task and closes the window |
| `palettes/omp.json` | The **omp** palette, fed by [`pj-palette --omp`](../shell/scripts.md#pj-palette): this tmux session's `<session>:omp` (open it, or start it when not running), every other tmux session's running omp, and a Quit item per session. Running agents have a green icon and show `open` or `hidden` |
| `palettes/workmux.json` | The **Workmux** palette (`prefix w`, or `ctrl+s` in a workmux sidebar pane), fed by [`workmux-palette`](../shell/scripts.md#workmux-palette): Agents (by status), Worktrees of the pane's repo, New, Workmux tools, Close, Merge, Remove. Its `query` item lists the typed text last; `enter` on it runs `workmux-palette --add <text>` (new worktree and session for that branch) |
| `palettes/sessions.json` | The **Sessions** palette (`prefix o`, Ghostty `ctrl+shift+o`), fed by [`tmux-sessions`](../shell/scripts.md#tmux-sessions): Sessions (the last one first, attached ones green), Windows, Zoxide, Config, Rename, Kill. Its `query` item lists the typed text last; `enter` on it runs `tmux-sessions --new <text>` |
| `hidden.json` | Hides the built-in **Switch Theme...** item, and with it the Appearance section: the palette follows `theme.json` |
| `shortcuts.json` | Ghostty `ctrl+shift` chords shown next to the built-in items they trigger (New Window → `Ctrl+Shift+T`, …) |
| `theme.json` | cyberdream: bg `#16181a`, panel `#1e2124`, selected `#243348` (the active-tab plate), fg `#ffffff`, muted `#7b8496`, accent `#5ea1ff`. Not applied on Omarchy (`.chezmoiignore.tmpl`). There, env/omarchy-desktop links `~/.config/tmux-palette/theme.json` to the active theme's `tmux-palette.json`, which `~/.config/omarchy/themed/tmux-palette.json.tpl` renders with the same derivations. Cyberdream comes out identical, Hazy Peak as bg `#cccccc`, panel `#bdbdbd`, selected `#adadad`, fg `#474747`, muted `#8a8a8a`, accent `#333333` |

### Persistence

resurrect saves sessions, windows, panes, cwds, pane contents, and a default set of programs (nvim, less, man, …) to `~/.local/share/tmux-resurrect` (`last` links to the newest save). Keys: `prefix C-s` saves, `prefix C-r` restores. continuum saves automatically every 10 minutes. When a tmux server starts and no other tmux server is running, continuum restores the last save. In practice that means the first Ghostty window after login or a reboot.

## tmux-nerd-font-window-name.yml

`show-name: false`, because `automatic-rename-format` supplies the name. The icon sits on the left, with a fallback icon and a blank multi-pane icon. Icons are defined for `mprocs`, `mm`, `macmon`, `make`, `zsh`, `nvim`, `devbox`, `psql`, `yazi`, `lazygit`, `gh`, `tv`, `docker`, `bun`, `node`, `npm`, `pnpm`, `go`, `bunx`, `claude`, `omp`, and `gitframe`. The plugin parses the YAML with awk and does not interpret `\U` escapes, so the glyphs are literal characters.

