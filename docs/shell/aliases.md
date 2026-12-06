# Aliases

Every alias and alias-like helper across fish, bash, and zsh, and where each one is defined.

## Single source

`.chezmoidata/aliases.yaml` holds the shell-agnostic aliases as a list of sections, each with `name`/`cmd` items. chezmoi loads the file as template data ([chezmoi data](../chezmoi/data.md)), and `dot_config/shell/aliases.sh.tmpl` ranges over it to produce `~/.config/shell/aliases.sh`, which `~/.bashrc` and `~/.zshrc` source:

**.chezmoidata/aliases.yaml**

```yaml
aliases:
  - section: "Editors / file managers"
    items:
      - { name: "e", cmd: "nvim" }
      # …
```

**~/.config/shell/aliases.sh**

```text
# Editors / file managers
alias e='nvim'
```

`dot_config/fish/conf.d/20-aliases.fish.tmpl` ranges over the same data to produce `~/.config/fish/conf.d/20-aliases.fish`, so every shell gets the same aliases. To add one, add it to the YAML and run `chezmoi apply`.

## Shared aliases

Defined in fish, bash and zsh.

### Editors / file managers

| Alias | Command |
| --- | --- |
| `e` | `nvim` |
| `e.f` | `cd ~/.local/share/chezmoi/dot_config/fish && yazi` |
| `e.k` | `yazi ~/.config/kitty` |
| `e.v` | `yazi ~/.config/nvim/lua` |
| `e.y` | `yazi ~/.config/yazi` |
| `e.t` | `nvim ~/.config/tmux/tmux.conf` |
| `hx` | `helix` |

`e.f` opens the fish config in the chezmoi source; in symlink mode `~/.config/fish` files are symlinks into it, so both edit the same files. kitty, nvim and yazi are external checkouts in `~/.config`; `~/.config/tmux/tmux.conf` is a symlink into this repo.

### Quick directory jumps

| Alias | Command |
| --- | --- |
| `cdc` | `cd ~/.config && yazi` |
| `cdl` | `cd ~/.local && yazi` |
| `cdw` | `cd ~/Downloads && yazi` |

### Tools

| Alias | Command |
| --- | --- |
| `dd` | `lazydocker` |
| `gg` | `lazygit` |
| `ff` | `exec fish` |
| `npx` | `bunx` |
| `sm` | `sudo micro` |
| `sd` | `ssh prad@<lan-host>` (a machine on the local network) |
| `oc` | `opencode` |
| `lc` | `leetcode` |
| `tk` | `task` |

`dd` shadows coreutils `dd` in interactive shells. Use `command dd` for the real one.

## fish-only aliases

In `20-aliases.fish.tmpl` after the generated block.

| Alias | Command |
| --- | --- |
| `vim` | `nvim` |
| `e.h` | `cd ~/.local/share/omarchy-desktop/dot_config/hypr && yazi` (the Hyprland config in the [desktop layer](https://prad.codes/env/omarchy-desktop)'s checkout) |
| `,,` | `cd ~/.local/share/chezmoi && yazi` |
| `..` | `cd ..` |

### Bun

| Alias | Command |
| --- | --- |
| `br` | `bun run` |
| `br.d` | `bun run dev` |
| `br.b` | `bun run build` |
| `br.t` | `bun run test` |
| `bi` | `bun install` |
| `bg` | `bun install -g` |
| `bx` | `bunx` |

`bg` replaces fish's job-control builtin. Use `builtin bg` to resume a background job.

## Shell-specific extras

All three shells define these outside the YAML: in `20-aliases.fish.tmpl` for fish, and in the tail of `aliases.sh.tmpl` for bash and zsh.

| Name | Kind | Definition |
| --- | --- | --- |
| `cpy` | alias (fish: function) | `wl-copy` if available (Wayland; not defined on macOS, or on Ubuntu without wl-clipboard) |
| `pst` | alias (fish: function) | `wl-paste` if available (same) |
| `q` | function | `exit`. Runs `ya emit quit` first when `$YAZI_ID` is set, so the parent yazi also quits |
| `celar`, `claer` | alias (fish: function) | `clear` (interactive only) |
| `ls` | alias (fish: function) | `eza --icons` when eza is installed (interactive only) |

## Abbreviations

No fish `abbr` definitions are committed. Abbreviations live in `fish_variables`, which chezmoi ignores.

## Related helpers

The following are functions or scripts, not aliases, and are documented elsewhere:

- `c`, `cd`, `y`/`yy`, `clip-last`, `ghg`, `ghn`, `gho`: per-shell functions ([fish](fish.md#functions), [bash and zsh](bash-zsh.md#per-shell-functions)).
- `pnpmf`, `pnpmfd`, `pnpmfr`, `pnpmfw`, `pnpmfx`: fish workspace helpers ([fish](fish.md#pnpm-helpers)).
- `ai`, `pj`, `gop`, `update`, and the other `~/.local/bin` tools: [Scripts](scripts.md).
