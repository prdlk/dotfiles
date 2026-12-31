# topgrade

The package upgrade step of `chezmoi update` and `update`.

| | |
| --- | --- |
| Source | `dot_config/topgrade.toml.tmpl` (rendered per OS) |
| Target | `~/.config/topgrade.toml` |
| Package | `topgrade` in [`packages.mise`](data.md#packagesmise) |
| Started by | [`topgrade-run`](scripts.md#topgrade-run), from [90-topgrade](chezmoi-scripts.md#90-topgrade) or [`update`](scripts.md#update) |

## Settings

| Setting | Value | Effect |
| --- | --- | --- |
| `assume_yes` | `true` | Yes to every package manager prompt |
| `ask_retry` | `false` | No retry prompt after a failed step |
| `pre_sudo` | Arch, Ubuntu | Asks for sudo once, at the start |
| `arch_package_manager` | `pacman` | |

## Steps

`[misc] only` is an allowlist: only these steps run. Pre-, post- and custom commands always run. topgrade otherwise runs every step it detects, and a new release adds more.

| Machine | `only` |
| --- | --- |
| Omarchy | `rustup`, `github_cli_extensions`, `tmux`, `vim`, `custom_commands` |
| macOS | `brew_formula`, `brew_cask`, `mise`, `rustup`, `github_cli_extensions`, `tmux`, `vim`, `custom_commands` |
| Arch without Omarchy, Ubuntu | `system`, `mise`, `rustup`, `github_cli_extensions`, `tmux`, `vim`, `custom_commands` |

| Step | Upgrades |
| --- | --- |
| `system` | pacman (Arch), apt (Ubuntu) |
| `brew_formula`, `brew_cask` | Homebrew formulae and casks |
| `mise` | `mise plugins update`, `mise self-update` when mise is not from a package manager (`mise.run`), `mise upgrade`: every [`packages.mise`](data.md#packagesmise) tool to its latest release. `mise upgrade` prunes the old version after its grace period. |
| `rustup` | The Rust toolchain that mise's `cargo:` tools build with |
| `github_cli_extensions` | `packages.shared.gh_extensions` |
| `tmux` | tpm's plugins |
| `vim` | Neovim's plugins (lazy.nvim sync, headless) |
| `custom_commands` | [Custom commands](#custom-commands) and `~/.config/topgrade.d` |

Omarchy has no `system` and no `mise`: the last custom command, "Omarchy update", runs `omarchy update`, which upgrades pacman and runs `mise up`. topgrade's `system` step would pass `-y` alone, which makes `omarchy update` unattended: no reboot offer, and a package conflict aborts. macOS has no `system`: `softwareupdate` stays manual.

Left out on purpose, though topgrade would detect them:

| Step | Reason |
| --- | --- |
| `chezmoi` | `chezmoi update` runs topgrade |
| `git_repos` | `chezmoi update` syncs the externals |
| `self_update` | mise upgrades topgrade |
| `cargo` | The crates are mise `cargo:` tools |
| `yazi` | `ya pkg upgrade` rewrites `dot_config/yazi/package.toml` |
| `uv`, `typst` | Their self-update overwrites the mise install |
| `atuin` | The "Atuin" custom command |
| `skills`, `github_cli_skills` | Skills come only from prdlk/skills |
| `restarts` | needrestart |

## Pre-commands

`[pre_commands]` run before every step.

| Name | Command |
| --- | --- |
| Agent skills to prdlk/skills (skillsync) | `sh -c` running `~/.local/bin/skillsync --yes`, only where the skills repo has a local checkout (`${GHQ_ROOT:-~/Code}/github.com/prdlk/skills`) |

topgrade runs pre-, post- and custom commands with `$SHELL -c`, fish in a terminal. A command that needs POSIX syntax (`${VAR:-default}`, `VAR=value cmd`) goes through `sh -c` or `env`.

[`skillsync`](scripts.md#skillsync) checks the skills on this machine against the repo's plugin groups. A skill that exists only here is reported, not moved: it needs a group, which `skillsync` on a terminal asks for. topgrade aborts the whole run when a pre-command fails; a failed skillsync (a dirty checkout) prints a warning instead and the upgrade continues.

## Custom commands

| Name | Command |
| --- | --- |
| Agent skills (prdlk/skills) | `~/.local/bin/skills-sync --pull`: the `skills.yaml` groups for the agent directories and as omp plugins |
| Atuin | `~/.atuin/bin/atuin update` (topgrade's own atuin step needs `atuin-update`, which atuin's installer does not ship) |
| Omarchy update (Omarchy) | `env OMARCHY_UPDATE_UNATTENDED=0 omarchy update -y` |

Custom commands are topgrade's last steps and run in file order, so "Omarchy update" runs after everything else. It is the full Omarchy update: free-space check, snapshot, keyrings, `pacman -Syu`, migrations, orphan removal, service restarts, `post-update` hooks, `mise up`, AUR packages, boot verification, then a reboot offer when the kernel changed. `-y` skips its start prompt (`topgrade-run` already asked); `OMARCHY_UPDATE_UNATTENDED=0` keeps the reboot offer and lets a package conflict be answered, both of which `-y` alone turns off. It asks for sudo itself.

## Post-commands

`[post_commands]` run after every step and the summary.

| Name | Command |
| --- | --- |
| System info (fastfetch) | `fastfetch`; on Omarchy it reads `/etc/fastfetch/config.jsonc`, which shows `OS: Omarchy <version>` |

A reboot accepted at the end of `omarchy update` skips it.

topgrade merges every file in `~/.config/topgrade.d/` before `topgrade.toml`, so their commands run first. The desktop layer ([os/envfiles](https://prad.codes/os/envfiles)) adds `topgrade.d/chaotic-aur.toml`: a "Chaotic-AUR" command (`pacman-chaotic-aur`) that puts the Chaotic-AUR repo back in `/etc/pacman.conf` when something removed it, before `omarchy update` upgrades from it.
