# Topgrade

The package half of `chezmoi update` and [`update`](../shell/scripts.md#update): after the pulled dotfiles are applied, topgrade upgrades the machine in a tmux window of its own, with system packages going through the native package manager.

[Topgrade](https://github.com/topgrade-rs/topgrade) runs every updater it finds in one pass: the system packages, then language toolchains and tools (rustup, npm and bun globals, gh extensions, tmux plugins, Neovim plugins, flatpak, and others).

| | |
| --- | --- |
| Source | `dot_config/topgrade.toml.tmpl` (rendered per OS; edit the template) |
| Target | `~/.config/topgrade.toml` |
| Packages | `topgrade`: AUR on Arch, Homebrew on macOS, mise on Ubuntu ([packages.yaml](../chezmoi/data.md#packagesyaml)) |
| Runs from | [`90-topgrade`](../chezmoi/scripts.md#90-topgrade) during `chezmoi update`, or [`update`](../shell/scripts.md#update) after every layer; both through [`topgrade-window`](../shell/scripts.md#topgrade-window) |

## When it runs

`chezmoi update` pulls the source, applies it, and then `.chezmoiscripts/run_after_90-topgrade.sh` execs [`topgrade-window`](../shell/scripts.md#topgrade-window), which starts topgrade in a tmux window (or detached session) named `topgrade` and returns at once. The script checks `CHEZMOI_COMMAND`, so a plain `chezmoi apply` (and `update --apply`, `dotsync`) never upgrades packages. [`update`](../shell/scripts.md#update) sets `UPDATE_DEFER_TOPGRADE=1` so the dotfiles' `chezmoi update` skips it, and starts topgrade itself once every layer is applied.

`[misc]` keeps the run unattended: `assume_yes = true` answers yes to every package manager prompt (`pacman --noconfirm`, `omarchy update -y`), and `ask_retry = false` goes on after a failed step instead of asking; its summary lists every step's result. Only the sudo password is asked, at the start: switch to the `topgrade` window to type it (and, on the first run of a new major version, to confirm you read its breaking changes). The window ends with `topgrade: every step OK` or `topgrade: failed steps (exit N); see the summary above`, also as a tmux message and topgrade's own desktop notification, and stays open until Enter. A failed step no longer fails `chezmoi update`: its status is in the window.

**Cooldown.** After a run where every step passed, `topgrade-window` records the time in `${XDG_STATE_HOME:-~/.local/state}/topgrade/last-ok` and skips any start within the next 6 hours (`TOPGRADE_COOLDOWN_HOURS`), printing `topgrade: skipped, every step passed N min ago`. A run with a failed step records nothing, so the next one always runs. `update --force`, `topgrade-window --force` or `TOPGRADE_FORCE=1 chezmoi update` run it anyway. topgrade itself has no such setting (checked against v18's config and changelog), so the cooldown lives in the launcher.

To upgrade packages without pulling the dotfiles, run `topgrade` (or `topgrade-window`) directly; `chezmoi update --exclude=scripts` updates the dotfiles without it.

The `cargo` step runs `cargo install-update -a` (from `cargo-update`, which uses `cargo-binstall`, both in `packages.shared.cargo`), so the crates update from prebuilt binaries where available.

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
| `git_repos` | the git checkouts in `$HOME` are chezmoi externals, synced by `chezmoi update`'s [05-externals](../chezmoi/scripts.md#05-externals) |
| `containers` | would pull `:latest` for every local image |
| `self_update` | topgrade comes from the package manager |
| `uv`, `typst` | their self-update would overwrite mise's installs; mise upgrades them (this also skips `uv tool upgrade`) |
| `yazi` | `ya pkg upgrade` rewrites `dot_config/yazi/package.toml`; bump plugin revisions there instead |
| `mise` (Omarchy) | `omarchy update` already runs `mise up` |
| `hyprpm` | no Hyprland plugins are installed; `hyprpm update` only failed |
| `hermes_agent` | `hermes update` stays manual on every host: goliath runs the Hermes gateway, and elsewhere `~/.local/bin/hermes` only proxies to it |
| `system` (macOS) | see above |

Everything else is topgrade's default.
