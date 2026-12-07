# About the tmux design

tmux is the center of the terminal setup. On Omarchy, [Ghostty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/ghostty.md) runs only tmux, and its `ctrl+shift` chords send tmux keys. kitty can host tmux too. On other machines, any terminal runs tmux. The terminals belong to the desktop layer; tmux and its palette are local files in this repo. The facts are in [tmux](../reference/tmux.md).

## Conventions across hosts

- Prefix `ctrl+b`. kitty and Ghostty translate chords into `\x02` plus a key, so one physical shortcut works in every host.
- `ctrl+h/j/k/l` moves between panes across nvim, kitty and tmux. Each layer hands the key to the next at its edge.
- Font: Victor Mono Nerd Font. Background opacity `0.9`; the compositor adds blur.

## Login shell

`default-command` is a small script that starts the login shell from the user database. tmux does not select the shell: `chsh` does. The command must stay one plain command. tmux-resurrect restores a pane as `cat <contents>; exec <default-command>`. A compound command made `exec` replace the shell, so every restored pane exited.

`default-shell` is `/bin/sh`, so `run-shell`, `if-shell`, `#()` jobs and popups run under a POSIX shell. Under fish, each of them paid about 55 ms of fish config load, and fish could not parse their sh syntax.

A tmux server gets the `PATH` of the process that started it. A server started over ssh gets only `/usr/local/bin:/usr/bin`, so `tmux-expose`, `bun` and `workmux` were missing. `tmux.conf` adds the Homebrew, mise shims and cargo directories when they exist.

## Tabs that look like kitty

The status line copies kitty's powerline tab bar. Inactive tabs use `bg=default`, so the transparent terminal shows through. This works only while every `window-status-*-style` is `default`, so `tmux.conf` sets all of them explicitly. A reload does not clear a value that an old plugin set.

The colors are user options (`@tab-*`). Omarchy renders a `tmux-colors.conf` for each theme, and a theme hook loads it, so a theme change recolors tmux without a reload. Over ssh, `host-accent --tmux` colors the active tab with the host accent. A remote tmux then never looks like a local one.

## Even panes

When the focus moves to another pane, `select-layout -E` spreads the panes evenly. A manual resize lasts until the next focus change. Some panes must keep their size: the treemux tree, the workmux sidebar, and splits with a fixed share. These panes have a marker option, and the hook skips their windows.

## Full-width popups that dim the background

Every popup opens through `popup-full.sh`: full width, just below the status line, so the tabs stay visible. `display-popup` does not expand formats in `-h`, so the script computes the height.

Popups set an explicit background. Ghostty applies `background-opacity` only to cells with the default background, so a popup without a background would show the pane through the blur.

tmux has no popup hooks. To dim the window behind a popup, `command-alias[100]` redefines `display-popup`: it sets a dim `window-style`, starts `popup-undim.sh`, and runs the real command. `popup-undim.sh` waits for the popup process to exit and removes the style. The alias is first in `tmux.conf`, because tmux parses a binding when it binds it.

## Treemux fork

The file tree is a fork of treemux. Upstream joins the tree to the current pane, so the tree can be in the middle of the window. The fork:

- makes a full-height column at the window edge (`split-window -hf`), with a width in percent of the window;
- moves it back to the edge after splits and layout changes (`anchor_sidebar.sh`);
- allows one tree per window, found by `@treemux-nvim-addr`;
- follows the shell cwd with a cheap watcher (`/proc`, no process on an idle tick);
- moves the tree over `nvim --server --remote-expr`: about 2 ms, against 60 ms with pynvim.

Opening takes about 70 ms; a `cd` shows in the tree in 25–45 ms. The tree forwards the editor's key mappings to the editor nvim, so the tree is not a dead end for keys. nvim has Neo-tree disabled; the tree is the only file tree.
