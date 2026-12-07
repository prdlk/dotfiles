# Aliases

Every alias and alias-like helper, and where it is defined. The source of the shared aliases is [`aliases.yaml`](data.md#aliasesyaml). To add an alias, see [Add an alias](../how-to/add-an-alias.md).

## Shared aliases

fish, bash and zsh define these.

| Section | Alias | Command |
| --- | --- | --- |
| Editors / file managers | `e` | `nvim` |
| | `e.f` | `cd ~/.local/share/chezmoi/dot_config/fish && yazi` |
| | `e.k` | `yazi ~/.config/kitty` |
| | `e.v` | `yazi ~/.config/nvim/lua` |
| | `e.y` | `yazi ~/.config/yazi` |
| | `e.t` | `nvim ~/.config/tmux/tmux.conf` |
| Quick directory jumps | `cdc` | `cd ~/.config && yazi` |
| | `cdl` | `cd ~/.local && yazi` |
| | `cdw` | `cd ~/Downloads && yazi` |
| Tools | `dd` | `lazydocker` (use `command dd` for coreutils `dd`) |
| | `gg` | `lazygit` |
| | `ff` | `exec fish` |
| | `npx` | `bunx` |
| | `sd` | `ssh prad@<lan-host>` |
| | `oc` | `opencode` |
| | `lc` | `leetcode` |
| | `tk` | `task` |

## fish-only aliases

The `$fish` list in `20-aliases.fish.tmpl` defines these, in the sections "Fish only" and "Bun".

| Alias | Command |
| --- | --- |
| `vim` | `nvim` |
| `e.h` | `cd ~/.local/share/omarchy-desktop/dot_config/hypr && yazi` (desktop layer checkout) |
| `,,` | `cd ~/.local/share/chezmoi && yazi` |
| `..` | `cd ..` |
| `br`, `br.d`, `br.b`, `br.t` | `bun run`, `bun run dev`, `bun run build`, `bun run test` |
| `bi` | `bun install` |
| `bg` | `bun install -g` (use `builtin bg` for job control) |
| `bx` | `bunx` |

## Extras in every shell

Defined outside the YAML: in `20-aliases.fish.tmpl` (as functions) and at the end of `aliases.sh.tmpl`.

| Name | Definition |
| --- | --- |
| `cpy`, `pst` | `wl-copy`, `wl-paste` when `wl-copy` exists. fish only: else `pbcopy`, `pbpaste` when `pbcopy` exists (macOS). |
| `q` | Exits the shell. If `$YAZI_ID` is set and `ya` exists, it runs `ya emit quit` first, so the parent yazi also quits. |
| `celar`, `claer` | `clear` (interactive shells only) |
| `ls` | `eza --icons` when eza exists (interactive shells only) |

fish does not alias `clear`, because `functions/clear.fish` defines it. The repo has no fish `abbr` definitions.

## Related helpers

These are functions or scripts, not aliases:

- `c`, `cd`, `y`, `yy`, `clip-last`, `ghg`, `ghn`, `gho`: shell functions. See [fish](fish.md#functions) and [bash and zsh](bash-zsh.md#functions).
- `pnpmf`, `pnpmfd`, `pnpmfr`, `pnpmfw`, `pnpmfx`: [fish pnpm helpers](fish.md#pnpm-helpers).
- `ai`, `pj`, `gop`, `update` and the other `~/.local/bin` tools: [Scripts](scripts.md).
