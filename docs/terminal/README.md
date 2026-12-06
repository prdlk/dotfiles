# Terminal

tmux and its command palette, configured by the dotfiles.

The terminal emulators live in the [Omarchy desktop layer](https://prad.codes/env/omarchy-desktop): [Ghostty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/ghostty.md), a tmux-only terminal whose `ctrl+shift` chords drive tmux, and [kitty](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/kitty.md) (plain, tmux host and herdr host). On other machines use any terminal and run tmux in it.

tmux and tmux-palette are plain files in this repo, symlinked into `~/.config` and edited in place; tpm and the treemux and tmux-palette-plugin forks are externals. Ghostty's chords are tmux bindings, so changing one touches both repos.

| Page | Source | What it covers |
| --- | --- | --- |
| [tmux](tmux.md) | local files: `dot_config/tmux/` and `dot_config/tmux-palette/`, plus the tpm external | Prefix, bindings, kitty-style tabs with Nerd Font icons, resurrect/continuum persistence |

## Shared conventions

- Font: VictorMono Nerd Font everywhere.
- Background opacity `0.9`, no window decorations; the compositor provides blur.
- Prefix `ctrl+b` in tmux. kitty and Ghostty translate chords into the prefix byte `\x02` plus a key, so the same physical shortcut works across hosts.
- `ctrl+h/j/k/l` moves between panes across nvim, kitty, and tmux (vim-aware handoff at every layer).
