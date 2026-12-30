# topgrade

The package upgrade step of `chezmoi update` and `update`.

| | |
| --- | --- |
| Source | `dot_config/topgrade.toml.tmpl` (rendered per OS) |
| Target | `~/.config/topgrade.toml` |
| Package | `topgrade`: AUR (Arch), Homebrew (macOS), mise (Ubuntu) |
| Started by | [`topgrade-run`](scripts.md#topgrade-run), from [90-topgrade](chezmoi-scripts.md#90-topgrade) or [`update`](scripts.md#update) |

## Settings

| Setting | Value | Effect |
| --- | --- | --- |
| `assume_yes` | `true` | Yes to every package manager prompt |
| `ask_retry` | `false` | No retry prompt after a failed step |
| `pre_sudo` | Arch, Ubuntu | Asks for sudo once, at the start |
| `arch_package_manager` | `pacman` | |

## System step

| Machine | Step |
| --- | --- |
| Omarchy | `system` off; the last custom command, "Omarchy update", runs `omarchy update` (see below) |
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
| `system` (Omarchy) | Its `omarchy update -y` is unattended: no reboot offer, a package conflict aborts. "Omarchy update" replaces it |
| `mise` (Omarchy) | `omarchy update` runs `mise up` |
| `hermes_agent` | `hermes update` stays manual |
| `github_cli_skills`, `skills` | Skills come only from prdlk/skills |
| `system` (macOS) | macOS updates stay manual |

Other steps use topgrade defaults. The `cargo` step runs `cargo install-update -a` (prebuilt binaries through `cargo-binstall`).

## Pre-commands

`[pre_commands]` run before every step.

| Name | Command |
| --- | --- |
| Agent skills to prdlk/skills (skillsync) | `sh -c` running `~/.local/bin/skillsync --yes`, only where the skills repo has a local checkout (`${GHQ_ROOT:-~/Code}/github.com/prdlk/skills`) |

topgrade runs pre-, post- and custom commands with `$SHELL -c`, fish in a terminal. A command that needs POSIX syntax (`${VAR:-default}`, `VAR=value cmd`) goes through `sh -c` or `env`.

[`skillsync`](scripts.md#skillsync) moves skills that exist only on this machine into the repo, commits and pushes them, and reinstalls them from it, so the custom commands below start from the pushed repo. topgrade aborts the whole run when a pre-command fails; a failed skillsync (a dirty checkout, a rejected push) prints a warning instead and the upgrade continues.

## Custom commands

| Name | Command |
| --- | --- |
| Agent skills (prdlk/skills) | `~/.local/bin/skills-sync --pull` |
| Atuin | `~/.atuin/bin/atuin update` (topgrade's own atuin step needs `atuin-update`, which atuin's installer does not ship) |
| Omarchy update (Omarchy) | `env OMARCHY_UPDATE_UNATTENDED=0 omarchy update -y` |

Custom commands are topgrade's last steps (only `restarts` follows) and run in file order, so "Omarchy update" runs after everything else. It is the full Omarchy update: free-space check, snapshot, keyrings, `pacman -Syu`, migrations, orphan removal, service restarts, `post-update` hooks, `mise up`, AUR packages, boot verification, then a reboot offer when the kernel changed. `-y` skips its start prompt (`topgrade-run` already asked); `OMARCHY_UPDATE_UNATTENDED=0` keeps the reboot offer and lets a package conflict be answered, both of which `-y` alone turns off. It asks for sudo itself.

## Post-commands

`[post_commands]` run after every step and the summary.

| Name | Command |
| --- | --- |
| System info (fastfetch) | `fastfetch`; on Omarchy it reads `/etc/fastfetch/config.jsonc`, which shows `OS: Omarchy <version>` |

A reboot accepted at the end of `omarchy update` skips it.

topgrade merges every file in `~/.config/topgrade.d/` before `topgrade.toml`, so their commands run first. The desktop layer ([os/envfiles](https://prad.codes/os/envfiles)) adds `topgrade.d/chaotic-aur.toml`: a "Chaotic-AUR" command (`pacman-chaotic-aur`) that puts the Chaotic-AUR repo back in `/etc/pacman.conf` when something removed it, before `omarchy update` upgrades from it.
