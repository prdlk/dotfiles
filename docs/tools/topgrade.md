# Topgrade

The package half of `chezmoi update`: after the pulled dotfiles are applied, topgrade upgrades the machine, with system packages going through the native package manager.

[Topgrade](https://github.com/topgrade-rs/topgrade) runs every updater it finds in one pass: the system packages, then language toolchains and tools (rustup, npm and bun globals, gh extensions, tmux plugins, Neovim plugins, flatpak, and others).

| | |
| --- | --- |
| Source | `dot_config/topgrade.toml.tmpl` (rendered per OS; edit the template) |
| Target | `~/.config/topgrade.toml` |
| Packages | `topgrade`: AUR on Arch, Homebrew on macOS, mise on Ubuntu ([packages.yaml](../chezmoi/data.md#packagesyaml)) |
| Runs from | [`90-topgrade`](../chezmoi/scripts.md#90-topgrade), during `chezmoi update` only |

## When it runs

`chezmoi update` pulls the source, applies it, and then `.chezmoiscripts/run_after_90-topgrade.sh` runs `topgrade`. The script checks `CHEZMOI_COMMAND`, so a plain `chezmoi apply` (and `dotup --apply`, `dotsync`) never upgrades packages. [`dotup`](../shell/scripts.md#dotup) runs `chezmoi update` for the dotfiles layer, so it upgrades packages once, before it updates the desktop layers.

topgrade asks things (sudo, what to do after a failed step, and on the first run of a new major version whether you have read its breaking changes), so the script runs it on the terminal. Without a terminal, or without topgrade installed, it prints a warning and the update still succeeds. A failed topgrade fails `chezmoi update`.

To upgrade packages without pulling the dotfiles, run `topgrade` directly; `chezmoi update --exclude=scripts` updates the dotfiles without it.

## System packages

| Machine | Package manager | How |
| --- | --- | --- |
| Omarchy | `omarchy update` | topgrade detects Omarchy (`/usr/share/omarchy`) and runs `omarchy update` as its `system` step. That upgrades pacman and AUR packages and mise's tools, so topgrade's `mise` step is off. `last = ["system"]` puts it after every other step, because it ends by offering a reboot when the kernel changed. |
| Arch | pacman | `arch_package_manager = "pacman"`; `pre_sudo` asks for sudo once at the start. |
| Ubuntu | apt | topgrade's `system` step; `pre_sudo` as on Arch. |
| macOS | Homebrew | topgrade's `brew_formula` and `brew_cask` steps. The `system` step (`softwareupdate`) is off: macOS updates stay manual. |

## Disabled steps

| Step | Why |
| --- | --- |
| `chezmoi` | `chezmoi update` is what runs topgrade |
| `git_repos` | the git checkouts in `$HOME` are chezmoi externals, refreshed by chezmoi |
| `containers` | would pull `:latest` for every local image |
| `self_update` | topgrade comes from the package manager |
| `uv`, `typst` | their self-update would overwrite mise's installs; mise upgrades them (this also skips `uv tool upgrade`) |
| `yazi` | `ya pkg upgrade` rewrites `dot_config/yazi/package.toml`; bump plugin revisions there instead |
| `mise` (Omarchy) | `omarchy update` already runs `mise up` |
| `system` (macOS) | see above |

Everything else is topgrade's default.
