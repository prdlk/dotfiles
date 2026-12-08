# topgrade

The package upgrade step of `chezmoi update` and `update`.

| | |
| --- | --- |
| Source | `dot_config/topgrade.toml.tmpl` (rendered per OS) |
| Target | `~/.config/topgrade.toml` |
| Package | `topgrade`: AUR (Arch), Homebrew (macOS), mise (Ubuntu) |
| Started by | [`topgrade-window`](scripts.md#topgrade-window), from [90-topgrade](chezmoi-scripts.md#90-topgrade) or [`update`](scripts.md#update) |

## Settings

| Setting | Value | Effect |
| --- | --- | --- |
| `assume_yes` | `true` | Yes to every package manager prompt |
| `ask_retry` | `false` | No retry prompt after a failed step |
| `pre_sudo` | Arch, Ubuntu | Asks for sudo once, at the start |
| `arch_package_manager` | `pacman` | |
| `last` | `["system"]` on Omarchy | `omarchy update` runs last (it can offer a reboot) |

## System step

| Machine | Step |
| --- | --- |
| Omarchy | `system` = `omarchy update` (pacman, AUR, mise tools) |
| Arch | `system` = pacman |
| Ubuntu | `system` = apt |
| macOS | `brew_formula`, `brew_cask`; `system` (`softwareupdate`) is off |

## Disabled steps

| Step | Reason |
| --- | --- |
| `chezmoi` | `chezmoi update` runs topgrade |
| `git_repos` | `chezmoi update` syncs the externals |
| `containers` | Would pull `:latest` for every image |
| `self_update` | The package manager installs topgrade |
| `uv`, `typst` | Their self-update overwrites the mise install |
| `yazi` | `ya pkg upgrade` rewrites `dot_config/yazi/package.toml` |
| `mise` (Omarchy) | `omarchy update` runs `mise up` |
| `hermes_agent` | `hermes update` stays manual |
| `github_cli_skills`, `skills` | Skills come only from prdlk/skills |
| `system` (macOS) | macOS updates stay manual |

Other steps use topgrade defaults. The `cargo` step runs `cargo install-update -a` (prebuilt binaries through `cargo-binstall`).

## Custom commands

| Name | Command |
| --- | --- |
| Agent skills (prdlk/skills) | `~/.local/bin/skills-sync --pull` |
| Atuin | `~/.atuin/bin/atuin update` (topgrade's own atuin step needs `atuin-update`, which atuin's installer does not ship) |
