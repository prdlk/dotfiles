# Apply scripts

Every run_ script chezmoi executes during apply, when each one fires, and what it does on each OS.

Eleven scripts run during `chezmoi apply`, all in `.chezmoiscripts/`, a directory whose scripts run as if they sat at the source root without creating a matching target directory; none sits at the repo root. Their numbers give the order, so `90-topgrade` is the very last. All but `45-tmux-plugins` and `90-topgrade` are templates; `20-gh-extensions` is a fish script, the rest use `#!/bin/sh` with `set -eu` (except `25-skills` and `45-tmux-plugins`, which use `set -u`). No script asks anything during `chezmoi apply`: every question is asked by `chezmoi init` ([Config](config.md)). Under `chezmoi update`, [90-topgrade](#90-topgrade) starts topgrade in a tmux window of its own, which asks for the sudo password there. What 10, 15 and 20 install is everything in [`packages.yaml`](data.md#packagesyaml); there is no per-machine selection. None of them touches the Omarchy desktop layer: [env/omarchy-desktop](https://prad.codes/env/omarchy-desktop) is installed and applied on its own ([Installation](../installation.md#omarchy-desktop-layer)).

## Execution order

`before_` scripts run before any file is written; `after_` scripts run after every file, symlink, and external is in place. Within a phase chezmoi runs scripts in ASCII order of their target names, so the numeric prefixes come first.

1. **05-externals (before, every apply)**

   Replace external targets that exist but are not git checkouts, as answered at `chezmoi init`; under `chezmoi update`, pull every external.

2. **06-overrides (before, every apply)**

   Move local files that replaced a managed link aside and re-link them.

3. **10-packages (before, onchange)**

   Install the system packages from `packages.yaml` with pacman and AUR, Homebrew, or apt.

4. **Files, symlinks, externals**

   chezmoi writes the target state and removes the `.chezmoiremove` targets.

5. **15-tools (after, onchange)**

   mise (Ubuntu), rustup and cargo crates, omp, global mise tools.

6. **20-gh-extensions (after, onchange)**

   Install gh extensions from a fish session.

7. **25-skills (after, onchange)**

   Install every skill in prdlk/skills, remove skills from other sources.

8. **30-bat-cache (after, onchange)**

   Rebuild bat cache when its theme or config changes.

9. **35-yazi-plugins (after, onchange)**

   Reinstall yazi plugins when the manifest changes.

10. **40-gpg-import (after, onchange)**

   Import the GPG public key and trust it ultimately.

11. **45-tmux-plugins (after, every apply)**

   Clone tmux plugins from `tmux.conf` that are missing.

12. **50-stale-links (after, every apply)**

   Remove links left behind by files deleted from the repo.

13. **90-topgrade (after, `chezmoi update` only)**

   Start topgrade in its own tmux window (`topgrade-window`) and return. Always last; skipped under [`update`](../shell/scripts.md#update), which starts topgrade after every layer.

| Script | Phase | Frequency | Re-run trigger |
| --- | --- | --- | --- |
| `.chezmoiscripts/run_before_05-externals.sh.tmpl` | before | every apply | Always runs; cheap unless a target is in the way |
| `.chezmoiscripts/run_before_06-overrides.sh.tmpl` | before | every apply | Always runs; one `git ls-files` and a stat per plain file |
| `.chezmoiscripts/run_onchange_before_10-packages.sh.tmpl` | before | onchange | The rendered package lists: a manifest edit or another OS family |
| `.chezmoiscripts/run_onchange_after_15-tools.sh.tmpl` | after | onchange | The rendered crate and mise lists (manifest edit); also the OS family |
| `.chezmoiscripts/run_onchange_after_20-gh-extensions.sh.tmpl` | after | onchange | The rendered extension list |
| `.chezmoiscripts/run_onchange_after_25-skills.sh.tmpl` | after | onchange | sha256 of `.skills` as JSON |
| `.chezmoiscripts/run_onchange_after_30-bat-cache.sh.tmpl` | after | onchange | sha256 of `dot_config/bat/themes/cyberdream.tmTheme` and `dot_config/bat/config` |
| `.chezmoiscripts/run_onchange_after_35-yazi-plugins.sh.tmpl` | after | onchange | sha256 of `dot_config/yazi/package.toml` |
| `.chezmoiscripts/run_onchange_after_40-gpg-import.sh` | after | onchange | Its own content: the public key it holds |
| `.chezmoiscripts/run_after_45-tmux-plugins.sh` | after | every apply | Always runs; only stats directories unless a plugin is missing |
| `.chezmoiscripts/run_after_50-stale-links.sh.tmpl` | after | every apply | Always runs; scans `$HOME`'s top level, `~/.config`, `~/.local/bin`, `~/.ssh` |
| `.chezmoiscripts/run_after_90-topgrade.sh` | after | every apply | Does nothing unless `CHEZMOI_COMMAND` is `update` and `UPDATE_DEFER_TOPGRADE` is unset |

`run_onchange_` scripts re-run whenever their rendered content differs from the last successful run. The package scripts render their package lists, so the manifest is the trigger. Others write a checksum of another file into a comment, so editing that file changes the script's content:

```sh
# skills hash: {{ .skills | toJson | sha256sum }}
```

`run_once_` scripts run once per unique rendered content and again only if that content changes or the previous run failed.

## 05-externals

`.chezmoiscripts/run_before_05-externals.sh.tmpl` clears the way for the `git-repo` externals in `.chezmoiexternals/*.toml` and `.chezmoiexternal.toml` and, under `chezmoi update`, syncs them (its list is rendered from those files, so new externals are covered without edits). chezmoi clones an external only into a missing or empty target; any other directory at the target stops the apply with a git error.

- Runs before every apply (`run_before_`). With every target missing, empty, or already a checkout it only stats directories and exits 0.
- It asks nothing. For each target that exists otherwise (a non-empty directory without `.git`, a file, or a symlink), `chezmoi init` already asked whether to replace it and recorded the answer in `data.replace` ([Config](config.md)):
- **Replace** (`true`, the default): moves the target to `<target>.bak-<YYYYmmdd-HHMMSS>` and runs `git clone <url> <target>`, so chezmoi finds a checkout and pulls. If the clone fails, the original is moved back and the script exits 1.
- **Keep** (`false`): the path is listed in `.chezmoiignore.tmpl`, so the external is skipped and the script does not check it.
- No answer (the target appeared after the last init): lists the targets and exits 1, which aborts the apply, telling you to run `chezmoi init` and apply again.

**Sync under `chezmoi update`.** No external sets `refreshPeriod`, so `chezmoi apply` only clones missing ones and never pulls. When chezmoi sets `CHEZMOI_COMMAND=update`, the script runs `git pull <pull.args>` (`--ff-only --no-rebase`, `GIT_TERMINAL_PROMPT=0`) in every existing checkout and prints `<target>: <old>..<new>` for each that moved. A checkout that cannot fast-forward (local commits, a conflicting dirty tree) is left as it is with `warning: <target>: git pull … failed; left as it was`; the update goes on. `chezmoi apply --refresh-externals` pulls through chezmoi instead.

## 06-overrides

`.chezmoiscripts/run_before_06-overrides.sh.tmpl` keeps symlink mode from stopping the apply. A tool that rewrites its config replaces the link with a regular file, and chezmoi would then ask whether to overwrite it. Before every apply, for each plain file of the repo (no template, `.age`, or attribute prefix such as `private_` or `executable_`) whose target is a regular file instead of the link:

- If it equals the repo's file, it is removed; otherwise it is moved to `<file>.bak-<YYYYmmdd-HHMMSS>` and the path printed.
- The link is recreated exactly as chezmoi writes it, so the apply has nothing to ask.

Exits 0 without doing anything when `git` is missing (a first apply has no links yet). On Omarchy, `~/.config/tmux-palette/theme.json` is skipped: the desktop layer links it.

## Retired targets

`.chezmoiremove` lists targets this repo used to write as real files or clones and no longer manages (retired `~/.local/bin` scripts, `~/.config/yazi.toml`, a retired bat syntax clone). chezmoi removes them on apply. Retired plain files were links and are handled by [50-stale-links](#50-stale-links) instead.

## 10-packages

`.chezmoiscripts/run_onchange_before_10-packages.sh.tmpl` installs every `packages.tools` entry of [`packages.yaml`](data.md#packagesyaml) with the OS package manager, chosen by the [os-family template](config.md#os-family). It runs before files are applied so the tools exist when configs land. For any other OS it prints a warning and installs nothing. The script uses `sudo` unless it runs as root.

On every OS it installs only what is not on the system yet: besides each package manager's own check below, a name that is already a command on `PATH` (mise's shims aside) is skipped, since a copy installed some other way, a source build or a vendor installer, brings files the package would collide with (ghostty's `xterm-ghostty` terminfo, an app in `/Applications`). Each list is installed in one transaction; when that fails, the packages are installed one at a time, and the ones that still fail (a file already on the system) are listed in `warning: not installed (files already on the system?): …` instead of stopping the apply.

### Arch (`arch`)

1. `pacman -T` filters the `arch` names down to those no installed package provides (so `mise-bin` satisfies `mise`, `yazi-git` satisfies `yazi`), then `pacman -S --needed --noconfirm` installs the rest that are not already on `PATH`.
2. Builds the AUR list from the `aur` keys and drops every name `pacman -T` says is already provided, so packages already installed from a sync repo (`[omarchy]`) are neither rebuilt nor replaced.
3. If anything is left and neither `yay` nor `paru` is installed, bootstraps `yay`: from a sync repo when `pacman -Si yay` finds one, otherwise by building `yay-bin` from the AUR with `makepkg -si` (installs `git` and `base-devel` first; skipped as root, since makepkg refuses root). Omarchy ships `yay`, so this is normally a no-op.
4. Runs `yay -S --needed --noconfirm` on the remaining names, falling back to `paru`. If no helper could be bootstrapped it prints `warning: no yay/paru and none could be bootstrapped — skipping AUR packages: …` and continues.

### macOS (`darwin`)

1. Looks for Homebrew at `/opt/homebrew/bin/brew` or `/usr/local/bin/brew`. If missing, runs Homebrew's official non-interactive installer (`NONINTERACTIVE=1`), which also installs the Xcode command line tools. That is why macOS needs nothing but `curl`.
2. Evaluates `brew shellenv` so `brew` is on `PATH` for the rest of the script.
3. Installs the `brew` formulae not yet in `brew list --formula` and not already on `PATH`, then the `cask` entries not yet in `brew list --cask`. Nothing already installed is upgraded.

### Ubuntu (`debian`)

1. `apt-get update`, then installs `ca-certificates`, `curl`, `gnupg`, `software-properties-common` and `xz-utils`.
2. Adds `ppa:fish-shell/release-4` when no fish-shell source is configured, then runs `apt-get update` again (the noble archive has fish 3.7; the fish config targets 4.x).
3. `apt-get install -y` of every `apt` entry.
4. When `~/.local/share/fonts/VictorMonoNerdFont` does not exist, downloads the nerd-fonts `VictorMono.tar.xz` release into it and runs `fc-cache -f` on it. (On Arch, pacman's fontconfig hook refreshes the cache.)

Ubuntu's `mise` entries are installed by [15-tools](#15-tools), after mise itself.

## 15-tools

`.chezmoiscripts/run_onchange_after_15-tools.sh.tmpl` installs the tools that do not come from the OS package manager. It prepends `~/.cargo/bin` and `~/.local/bin` to `PATH`, since chezmoi's environment can predate the shell config that adds them. Any failing step aborts the script, so chezmoi keeps the old hash and retries on the next apply.

| Step | Condition | Action |
| --- | --- | --- |
| Homebrew environment | macOS | Evaluates `brew shellenv` so `cargo`, `mise` and `jq` from Homebrew are found |
| mise | Ubuntu, `mise` not on `PATH` | `curl -fsSL https://mise.run \| sh` (mise is in neither apt nor the manifest's apt list; Arch and macOS get it from pacman/Homebrew) |
| rustup | `packages.shared.cargo` not empty, `cargo` not on `PATH` | `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \| sh -s -- -y --no-modify-path`. `-y` because there is no prompt under chezmoi; `--no-modify-path` because the shell rc files are symlinks into this repo and already source `~/.cargo/env` |
| cargo-binstall | `cargo-binstall` not on `PATH` | Installed from its release binary (`install-from-binstall-release.sh`) |
| cargo crates | every OS | `cargo binstall --no-confirm --locked --disable-telemetry <crate>` for each `packages.shared.cargo` entry missing from `cargo install --list`: a prebuilt binary where one exists, a source build otherwise |
| mise tools | `mise` installed (warning otherwise) | `mise use -g <tools…>` for each entry absent from `mise ls --global --json`, then `mise install <tools…>`. The list is the `packages.shared.mise` items on every OS plus, on Ubuntu, the `mise` spec of each `packages.tools` entry that has no `apt`. A tool already in the global config keeps its pinned version. omp comes from here |
| old omp binary | `~/.local/bin/omp` is a regular file and `mise which omp` resolves | Deletes it: a copy from omp's own installer (`omp.sh/install`) sits ahead of mise's shims on `PATH` |

The re-run trigger is the rendered crate and mise lists, which change with the manifest and the OS family. strata (the folder handler) is no longer installed here; it moved to the [desktop layer](https://prad.codes/env/omarchy-desktop/src/branch/main/README.md#scripts).

## 20-gh-extensions

`.chezmoiscripts/run_onchange_after_20-gh-extensions.sh.tmpl` installs each `packages.shared.gh_extensions` entry. It is a fish script (`#!/usr/bin/env fish`), so fish sources `~/.config/fish` first: `PATH` (mise, `~/.local/bin`, `~/.cargo/bin`) and `GITHUB_TOKEN` (from `gh auth token` in `conf.d/10-env.fish`) are those of a fish session. It runs after every file is applied and after [15-tools](#15-tools), so the fish config and `~/.cargo/env.fish` exist.

- Exits 0 with `warning: gh not installed — skipping extensions` if `gh` is missing.
- Exits 0 with `warning: gh not authenticated — run 'gh auth login', then 'chezmoi apply' again` if `gh auth status` fails.
- Reads `gh extension list`, then runs `gh extension install <repo>` only for extensions not already present.
- Exits 1 listing the failed extensions if any install failed, so the next apply retries.

> [!WARNING]
> A skipped run still exits 0, so chezmoi records this content as done and a plain re-apply does not retry it, despite what the warning text says. After `gh auth login`, either run `gh extension install` for each entry by hand, or clear chezmoi's onchange state with `chezmoi state delete-bucket --bucket=entryState` and apply again (this re-runs every `run_onchange_` script).

## 25-skills

`.chezmoiscripts/run_onchange_after_25-skills.sh.tmpl` installs every agent skill in the one source in [`skills.yaml`](data.md#skillsyaml), [prdlk/skills](https://github.com/prdlk/skills), with the Skills CLI (`npx -y skills@1.7.0`). See [Skills](../ai/skills.md).

- Puts `~/.local/share/mise/shims` first on `PATH` (node/npx come from mise, and a first apply runs before any shell has activated it), then exits 0 with a warning if `npx` or `jq` is still missing.
- One-time migration: deletes any directory in `~/.agents/skills` or `~/.claude/skills` that contains symlinks into the chezmoi source directory (the old vendored layout), removes `~/.agents/.skill-lock.json` if it is a symlink into the source directory, and deletes the old state file `~/.local/state/chezmoi/skills.txt`.
- Runs `skills add <source> -g -y -a <agents> --skill '*'`.
- Reads the CLI's lock (`${XDG_STATE_HOME:-~/.local/state}/skills/.skill-lock.json`) and removes every skill whose recorded source is not `prdlk/skills`, with `skills remove -g -y`. Skills installed by packages are not in the lock and stay.
- Exits 1 if the install or the removal failed, so chezmoi keeps the old hash and retries on the next apply. A failed install removes nothing.

## 30-bat-cache

`.chezmoiscripts/run_onchange_after_30-bat-cache.sh.tmpl` rebuilds bat's syntax and theme cache when the managed inputs change. It hashes `dot_config/bat/themes/cyberdream.tmTheme` and `dot_config/bat/config`, exits quietly if `bat` is missing, and otherwise runs `bat cache --build`. This registers the cyberdream theme.

## 35-yazi-plugins

`.chezmoiscripts/run_onchange_after_35-yazi-plugins.sh.tmpl` reinstalls yazi plugins whenever `dot_config/yazi/package.toml` changes (the template hashes the source file). It exits quietly if `ya` is missing or `${XDG_CONFIG_HOME:-$HOME/.config}/yazi/package.toml` does not exist, and otherwise runs `ya pkg install`. If that fails, it deletes ya's clone cache (`${XDG_CACHE_HOME:-$HOME/.cache}/yazi/packages`), since clones made by an older ya can break a newer one, and retries once. The plugins land in `~/.config/yazi/plugins/`, which chezmoi does not manage apart from the vendored `bunny.yazi`. The plugin list is on the [yazi page](../tools/yazi.md).

## 40-gpg-import

`.chezmoiscripts/run_onchange_after_40-gpg-import.sh` (a plain script) holds the armored GPG public key, imports it with `gpg --batch --import` and sets its ownertrust to ultimate (`<fingerprint>:6:` into `gpg --import-ownertrust`); the fingerprint is read from the key with `gpg --show-keys`. It exits quietly without `gpg`. The secret keys are the age-encrypted `~/.gnupg/private-keys-v1.d/<keygrip>.key` files, written before it in the file phase on machines with the [master password](config.md#master-password); gpg-agent finds them by keygrip once the public key is in the keyring. See [GPG](../tools/gpg.md).

## 45-tmux-plugins

`.chezmoiscripts/run_after_45-tmux-plugins.sh` (a plain script, not a template) gives a new machine its tmux plugins without `prefix I`.

- Reads every `set -g @plugin '<owner>/<repo>[#branch]'` line of `${XDG_CONFIG_HOME:-~/.config}/tmux/tmux.conf`; exits 0 if the file is missing.
- For each plugin whose directory under `~/.config/tmux/plugins/` (where tpm keeps them) is missing: `git clone --depth 1 --recursive --shallow-submodules`, from `https://github.com/<owner>/<repo>` (or the full URL when one is given), on the `#branch` if set.
- tpm is one of the `@plugin` lines. The [`.chezmoiexternal.toml`](externals-and-ignore.md#chezmoiexternaltoml) clone normally puts it in place first; this covers it if not.
- Plugins install their own dependencies when tmux loads them (`tmux-palette-plugin` runs `bun install`). Updates stay with tpm (`prefix U`).
- Runs after every apply; with every plugin present it only stats directories. Exits 1 listing any plugin whose clone failed, after trying the rest.

## 50-stale-links

`.chezmoiscripts/run_after_50-stale-links.sh.tmpl` cleans up after files deleted from the repo: chezmoi never removes a target whose source is gone, so in symlink mode the old link stays, pointing at nothing. After every apply it removes each dangling link into the source directory found in `$HOME`'s top level, `~/.config`, `~/.local/bin` and `~/.ssh`, prints `removed stale link <path>`, and removes the directories that leaves empty. It runs after the apply so that a renamed source (a plain file turned template) is relinked first.

## 90-topgrade

`.chezmoiscripts/run_after_90-topgrade.sh` makes `chezmoi update` upgrade packages too. It runs on every apply but exits at once unless chezmoi set `CHEZMOI_COMMAND=update`, so `chezmoi apply` never upgrades anything; it also exits when `UPDATE_DEFER_TOPGRADE` is set, which [`update`](../shell/scripts.md#update) does so topgrade starts once after every layer instead. Otherwise it execs `~/.local/bin/topgrade-window` ([Scripts](../shell/scripts.md#topgrade-window)): topgrade runs in a tmux window (or detached session) named `topgrade`, so `chezmoi update` returns at once (`~/.config/topgrade.toml`: `omarchy update` on Omarchy, pacman on Arch, apt on Ubuntu, Homebrew on macOS, then the tool updaters; see [Topgrade](../tools/topgrade.md)). Failed topgrade steps no longer fail `chezmoi update`: the status is in that window. `chezmoi update --exclude=scripts` skips it.
