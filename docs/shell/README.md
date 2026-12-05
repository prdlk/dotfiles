# Shell

fish, bash, and zsh with shared aliases, the starship prompt, atuin history, and the ~/.local/bin scripts.

fish is the main interactive shell. bash and zsh are set up to feel the same: they share aliases, the prompt, atuin history, and ports of the cd-style helper functions. Every other helper (`czs`, `gtm`, `yays`, `hermes`, `omp-continue`, `ai`, …) is a POSIX or bash script in `~/.local/bin`, so each has a single implementation that all three shells call.

| Page | Covers |
| --- | --- |
| [fish](fish.md) | `~/.config/fish`: `config.fish`, every `conf.d/` file (PATH, env, aliases, ssh-agent, tool init, secrets by name), vi-mode key bindings, the cyberdream theme, completions, the nvm.fish plugin, and every function in `functions/` |
| [bash and zsh](bash-zsh.md) | `~/.bashrc`, `~/.zshrc`, zsh and bash key bindings, `~/.config/shell/aliases.sh`, per-shell function ports |
| [Aliases](aliases.md) | Every alias from `.chezmoidata/aliases.yaml` plus the fish-only and shell-specific ones |
| [Scripts](scripts.md) | Every general-purpose executable in `~/.local/bin` (`pj`, `ghn`, `gop`, `czs`, `gtm`, `hermes`, `omp-continue`, `mtime-sort`, `atuin-pick`, …) |
| [Starship](starship.md) | `~/.config/starship.toml`: format, modules, symbols, cyberdream palette |
| [atuin](atuin.md) | `~/.config/atuin`: history search settings, AI inline integration, cyberdream theme |

## Shared across shells

| Concern | fish | bash | zsh |
| --- | --- | --- | --- |
| Aliases | `conf.d/20-aliases.fish` (hand-maintained) | `~/.config/shell/aliases.sh` (rendered from YAML) | same as bash |
| Prompt | starship + transient prompt | starship | starship + transient prompt |
| History | atuin (hishtory also sourced if installed) | atuin | atuin, plus suvadu if installed |
| Key bindings | vi mode plus custom binds | atuin defaults only | emacs keymap plus ports of the fish binds |
| cd-style helpers | `functions/*.fish` | `~/.config/bash/functions/*.bash` | `~/.config/zsh/functions/*.zsh` |
| Directory jumping | `cd` wrapper with zoxide fallback, `zoxide init` | `cd` wrapper | `cd` wrapper |

## Theme

fish syntax colors, `FZF_DEFAULT_OPTS`, the starship palette, and the atuin theme all use **cyberdream** ([cyberdream.nvim](https://github.com/scottmckendry/cyberdream.nvim)). In fish, `40-tools.fish` also replays quickshell's wallpaper-generated terminal color sequences if that file exists.

## Platforms

Everything in this section applies on Arch, macOS and Ubuntu. The desktop helpers (`omarchy-*`, `kitty-day-save`, `cp-appid`, `free-router`) are not in this repo; they come with the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/docs/scripts.md) on Omarchy machines. A few helpers assume Wayland: `mdcp` and the `cpy`/`pst` aliases use `wl-copy`/`wl-paste`.

On macOS, bash, zsh and fish put Homebrew on `PATH` (`brew shellenv`), and bash and zsh run `mise activate`.

## Packages

`.chezmoidata/packages.yaml` supplies the shell tooling through the OS package manager (pacman, Homebrew or apt; mise for Ubuntu tools apt lacks): `fish`, `zsh`, `starship`, `atuin`, `zoxide`, `fzf`, `fd`, `ripgrep`, `bat`, `jq`, `gum`, `yazi`, and `lazygit`. `eza`, `glow`, `zsh-syntax-highlighting` and `suvadu` are used when present but not installed by this repo. See [chezmoi scripts](../chezmoi/scripts.md).
