# Platforms

What changes per operating system. There are no machine roles: the OS family and the Omarchy check decide everything.

## os-family

`.chezmoitemplates/os-family` renders one word. Use `{{ template "os-family" . }}`, or `includeTemplate "os-family" .` to keep the result in a variable.

| Output | Machines |
| --- | --- |
| `arch` | Linux whose `osRelease.id` or `idLike` contains `arch`: Arch, Omarchy |
| `debian` | Linux whose `id` or `idLike` contains `debian` or `ubuntu`: Ubuntu, Debian |
| `darwin` | macOS |
| empty | Any other OS. [10-packages](chezmoi-scripts.md#10-packages) prints a warning and installs nothing. |

Consumers: `run_onchange_before_10-packages.sh.tmpl` (selects the package manager) and `run_onchange_after_15-tools.sh.tmpl` (removes the `replaces` packages with brew or pacman, loads Homebrew on macOS).

## Per-OS differences

| | Arch / Omarchy | macOS | Ubuntu (24.04) |
| --- | --- | --- | --- |
| Prerequisites | `sudo` | `curl` | `sudo`, `curl` |
| System packages | pacman, plus AUR through `yay` or `paru` | Homebrew formulae and casks | apt |
| `packages.tools` keys | `arch`, `aur` | `brew`, `cask` | `apt` |
| CLI tools | mise ([`packages.mise`](data.md#packagesmise)) | mise | mise |
| Bootstrapped | `yay`, if no AUR helper exists | Homebrew (with the Xcode command line tools) | mise (`https://mise.run`), the fish 4 PPA |
| Victor Mono Nerd Font | `ttf-victor-mono-nerd` package | `font-victor-mono-nerd-font` cask | Download into `~/.local/share/fonts/VictorMonoNerdFont`, then `fc-cache` |
| fish (init step 5) | pacman | Homebrew | `ppa:fish-shell/release-4` |
| Upgrades (topgrade) | `system` (pacman) and `mise`; on Omarchy the "Omarchy update" custom command (`omarchy update`, which runs `mise up`) instead | `brew_formula`, `brew_cask`, `mise`; `softwareupdate` is off | `system` (apt) and `mise` |
| Omarchy desktop layer | Installed separately when `omarchy` is on `PATH` | Not available | Not available |
| Window manager | Hyprland, from the desktop layer | [OmniWM](omniwm.md) (`omniwm` cask, `~/.config/omniwm`) | None |

## Known gaps

- The `cpy` and `pst` aliases need `wl-copy` and `wl-paste` (Wayland). On macOS, only fish has them (with `pbcopy`, `pbpaste`). Ubuntu without wl-clipboard does not have them.
- lazygit's link opener is `omarchy-launch-webapp`, and its clipboard commands are `wl-copy` and `wl-paste`. They work only on Omarchy.
- Ubuntu gets the Ghostty config but not Ghostty; Arch gets Ghostty from the desktop layer, macOS from its cask. kitty comes with the desktop layer only.
- Ubuntu does not get `imagemagick`: noble ships ImageMagick 6, and yazi calls `magick` (version 7).

## Omarchy conditions in this repo

This repo has one Omarchy condition: with `omarchy` on `PATH`, `.chezmoiignore.tmpl` ignores `.config/tmux-palette/theme.json`. The desktop layer links that file to the active theme. See [Layers](../explanation/layers.md).
