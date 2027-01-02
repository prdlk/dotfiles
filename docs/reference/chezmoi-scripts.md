# chezmoi scripts

Every `run_` script in `.chezmoiscripts/`. Scripts in that directory run as if they were at the source root, and they make no target directory.

## Order

`before_` scripts run before chezmoi writes files. `after_` scripts run after every file, symlink and external is in place. In a phase, chezmoi runs scripts in ASCII order of their names, so the number sets the order.

| # | Script | Phase | Runs | Does |
| --- | --- | --- | --- | --- |
| 1 | [`run_before_05-externals.sh.tmpl`](#05-externals) | before | Every apply | Replaces externals that are in the way; pulls them under `chezmoi update` |
| 2 | [`run_before_06-overrides.sh.tmpl`](#06-overrides) | before | Every apply | Moves aside local files that replaced a symlink |
| 3 | [`run_onchange_before_10-packages.sh.tmpl`](#10-packages) | before | Package lists change | System packages |
| — | Files, symlinks, externals | — | Every apply | Also removes the `.chezmoiremove` targets |
| 4 | [`run_onchange_after_15-tools.sh.tmpl`](#15-tools) | after | `packages.mise` or the Install choice changes | mise (where missing), atuin, rustup (full), mise tools, removal of what they replace |
| 5 | [`run_onchange_after_20-gh-extensions.sh.tmpl`](#20-gh-extensions) | after | Extension list changes | gh extensions |
| 6 | [`run_onchange_after_25-skills.sh.tmpl`](#25-skills) | after | sha256 of `.skills` (as JSON) or `dot_local/bin/executable_skills-sync.tmpl` changes | Agent skills |
| 7 | [`run_onchange_after_30-bat-cache.sh.tmpl`](#30-bat-cache) | after | sha256 of `dot_config/bat/themes/{hazy-peak,cyberdream}.tmTheme` or `dot_config/bat/config` changes | `bat cache --build` |
| 8 | [`run_onchange_after_35-yazi-plugins.sh.tmpl`](#35-yazi-plugins) | after | sha256 of `dot_config/yazi/package.toml` changes | `ya pkg install` |
| 9 | [`run_onchange_after_40-gpg-import.sh`](#40-gpg-import) | after | The public key in it changes | GPG public key and trust |
| 10 | [`run_onchange_after_42-omp-auth.sh.tmpl`](#42-omp-auth) | after | sha256 of `omp-agent.db.gz.age` or `omp-credential-key.age` changes; only with a usable age key | omp database and credentials |
| 11 | [`run_after_44-tmux-images.sh`](#44-tmux-images) | after | Every apply; builds when the tmux checkout's commit changed | tmux master with images, into `~/.local` |
| 12 | [`run_after_45-tmux-plugins.sh`](#45-tmux-plugins) | after | Every apply | Clones missing tmux plugins |
| 13 | [`run_onchange_after_47-omniwm-icons.sh.tmpl`](#47-omniwm-icons) | after | sha256 of the `iconOverrides` entries in `dot_config/omniwm/settings.luau` changes; macOS only | The OmniWM bar's greyscale app icons |
| 14 | [`run_after_50-stale-links.sh.tmpl`](#50-stale-links) | after | Every apply | Removes dangling links |
| 15 | [`run_after_90-topgrade.sh`](#90-topgrade) | after | `chezmoi update` only | Starts topgrade |

General facts:

- `20-gh-extensions` is a fish script. The other scripts use `#!/bin/sh` with `set -eu` (`25-skills`, `44-tmux-images` and `45-tmux-plugins` use `set -u`).
- `40-gpg-import`, `44-tmux-images`, `45-tmux-plugins` and `90-topgrade` are not templates.
- No script asks a question, except the topgrade confirm that `90-topgrade` reaches through `topgrade-run` (`chezmoi update` only). `chezmoi init` asks everything else ([Init](init.md)).
- A `run_onchange_` script runs again when its rendered content changes. The package scripts render their lists, so a manifest edit is the trigger. Other scripts hold a checksum comment, for example `# package.toml hash: {{ include "dot_config/yazi/package.toml" | sha256sum }}`.
- An `onchange` script that exits non-zero runs again on the next apply. One that exits 0 does not.
- No script touches the Omarchy desktop layer.

## 05-externals

- With every target missing, empty or a checkout, the script only checks directories and exits 0.
- For a target in the way (a non-empty directory without `.git`, a file or a symlink), it uses the init answer in `data.replace`:
  - `true`: moves the target to `<target>.bak-<YYYYmmdd-HHMMSS>` and runs `git clone <url> <target>`. If the clone fails, it moves the original back and exits 1.
  - `false`: the target is ignored, so the script does not check it.
  - No answer: it lists the targets and exits 1. This stops the apply with a request to run `chezmoi init`.
- Under `chezmoi update` (`CHEZMOI_COMMAND=update`), it runs `git pull <pull.args>` with `GIT_TERMINAL_PROMPT=0` in every checkout. See [Externals](externals.md#behavior-per-command).

## 06-overrides

A tool that rewrites its config can replace a symlink with a regular file. chezmoi would then ask before it overwrites the file. Before every apply, the script checks each plain repo file under `dot_*` whose target is a regular file. A plain file is a file whose own name has no attribute prefix and does not end in `.tmpl` or `.age`. The attributes of a parent directory do not count: the files in `dot_omp/private_agent/` are plain files. To get the target path, the script removes the `exact_`, `private_` and `readonly_` directory prefixes and changes `dot_` to `.`. For each match:

- If the file equals the repo file, the script removes it. Otherwise it moves the file to `<file>.bak-<YYYYmmdd-HHMMSS>` and prints the path.
- It makes the symlink again, as chezmoi writes it.

This also relinks the files of an old checkout that is now local in the repo, for example the old `~/.omp` checkout. See [Move off the old omp checkout](../how-to/work-with-externals.md#move-off-the-old-omp-checkout).

It exits 0 without action when `git` is missing. On Omarchy it skips `~/.config/tmux-palette/theme.json`.

## 10-packages

Installs every `packages.tools` entry (what mise does not install) of [`packages.yaml`](data.md#packagesyaml) for the [OS family](platforms.md#os-family). It uses `sudo` unless it runs as root. It installs only what is missing:

- It skips a name that is already a command on `PATH` (mise shims excluded). A copy from another source would collide with the package files.
- It installs each list in one transaction. If that fails, it installs packages one at a time and lists the failures in `warning: not installed (files already on the system?): …`. The apply continues.

| Family | Steps |
| --- | --- |
| `arch` | 1. `pacman -T` removes `arch` names that an installed package provides (`mise-bin` provides `mise`). 2. `pacman -S --needed --noconfirm` installs the rest. 3. The `aur` names go through the same `pacman -T` filter. 4. With AUR names left and no `yay` or `paru`, it bootstraps `yay`: from a sync repo if `pacman -Si yay` finds it, else it builds `yay-bin` with `makepkg -si` (not as root). 5. `yay -S --needed --noconfirm` (else `paru`). Without a helper, it prints `warning: no yay/paru and none could be bootstrapped — skipping AUR packages: …`. |
| `darwin` | 1. Finds `brew` at `/opt/homebrew/bin/brew` or `/usr/local/bin/brew`, else runs Homebrew's official installer with `NONINTERACTIVE=1`. 2. Loads `brew shellenv`. 3. Marks `brew` formulae that are installed only as another formula's dependency as installed on request (`brew tab --installed-on-request`), so removing that formula doesn't autoremove them. 4. Installs missing `brew` formulae, then missing `cask` entries. It upgrades nothing. |
| `debian` | 1. `apt-get update`, then `ca-certificates`, `curl`, `gnupg`, `software-properties-common`, `xz-utils`. 2. Adds `ppa:fish-shell/release-4` if no `fish-shell` source exists, then `apt-get update`. 3. `apt-get install -y` of every `apt` entry. 4. If `~/.local/share/fonts/VictorMonoNerdFont` is missing, downloads nerd-fonts `VictorMono.tar.xz` into it and runs `fc-cache -f`. |

For any other OS it prints a warning and installs nothing.

## 15-tools

Installs mise, atuin, rustup and every mise tool, then removes what they replace. It puts `~/.cargo/bin` and `~/.local/bin` first on `PATH`. It runs again when `packages.mise` or the Install choice changes.

| Step | Condition | Action |
| --- | --- | --- |
| Homebrew environment | macOS | `brew shellenv` |
| mise | No `mise` (always on Ubuntu; elsewhere a fallback for a failed package install) | `curl -fsSL https://mise.run \| sh`, into `~/.local/bin` |
| atuin | `~/.atuin/bin/atuin` missing | `curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh \| ATUIN_NO_MODIFY_PATH=1 sh -s -- --non-interactive --only`: the binary only, no `atuin setup`, no rc file edits |
| Old atuin | A package-manager or mise atuin is installed | `sudo pacman -Rns --noconfirm atuin` (Arch), `brew uninstall --formula atuin` (macOS), `mise unuse -g atuin` (every OS); a failure is a warning |
| rustup | Full install, no `cargo` | `curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \| sh -s -- -y --no-modify-path` |
| mise tools | Every OS | `mise install --yes` from `$HOME`: every tool in the global config (`~/.config/mise/conf.d/dotfiles.toml` and the local `config.toml`) that is missing. mise skips a tool whose `os` does not match. |
| Replaced packages | `mise where <tool>` succeeds | For each `replaces` entry: `brew uninstall --formula` (macOS), `sudo pacman -Rns --noconfirm` of the `aur` name (Arch). A package that another one depends on stays, with a warning. |
| Old crates | `cargo` installed | `cargo uninstall` of `tmux-expose` and `cargo-binstall` once mise has them, and of `cargo-update` always |
| Old omp binary | `~/.local/bin/omp` is a regular file and `mise which omp` resolves | Deletes the file, because it is in front of the mise shims on `PATH` |

A failed `mise install` fails the script after the cleanup, so the next apply tries again. Any other failed step stops the script.

rustup, not mise's `rust`: a global mise `rust` sets `RUSTUP_TOOLCHAIN`, which overrides every project's `rust-toolchain.toml`. `--no-modify-path`: the shell rc files already source `~/.cargo/env`.

## 20-gh-extensions

Installs each `packages.shared.gh_extensions` entry. fish runs it, so `PATH` is that of a fish session. It appends `~/.local/share/mise/shims` to `PATH`, since 15-tools may have just installed gh.

- No `gh`: prints `warning: gh not installed — skipping extensions` and exits 0.
- `gh auth status` fails: prints `warning: gh not authenticated — run 'gh auth login', then 'chezmoi apply' again` and exits 0.
- Otherwise it runs `gh extension install <repo>` for each extension not in `gh extension list`. It exits 1 and lists failures, if any.

> **Warning:** A skipped run exits 0, so a plain `chezmoi apply` does not run it again. See [Troubleshoot](../how-to/troubleshoot.md#gh-extensions-are-missing).

## 25-skills

Runs [`skills-sync`](scripts.md#skills-sync). A failed sync exits 1, so the next apply tries again.

## 30-bat-cache

Runs `bat cache --build`, which registers the Hazy Peak and cyberdream themes. It appends the mise shims to `PATH`. It exits 0 if `bat` is missing.

## 35-yazi-plugins

Runs `ya pkg install`, with the mise shims appended to `PATH`. It exits 0 if `ya` or `${XDG_CONFIG_HOME:-$HOME/.config}/yazi/package.toml` is missing. If the install fails, it deletes `${XDG_CACHE_HOME:-$HOME/.cache}/yazi/packages` and tries once more. Plugins go into `~/.config/yazi/plugins/`, which chezmoi does not manage (except the vendored `bunny.yazi`).

## 40-gpg-import

Holds the armored GPG public key. It runs `gpg --batch --import`, then sets ownertrust to ultimate (`<fingerprint>:6:` into `gpg --import-ownertrust`). It exits 0 without `gpg`. See [SSH and GPG](ssh-and-gpg.md#gpg).

## 42-omp-auth

Restores omp's database, `~/.omp/agent/agent.db`, from `omp-agent.db.gz.age` (the encrypted snapshot), and omp's credential key from `omp-credential-key.age`. See [omp](omp.md#credentials).

- It renders only when `~/.config/chezmoi/key.txt` is the identity of the age recipient (template `.chezmoitemplates/age-key`) and `omp-agent.db.gz.age` exists. Otherwise the script is empty and does not run.
- Comments hold the sha256 of both files, so the script runs again when either changes.
- It puts `~/.local/bin` and the mise shims (`~/.local/share/mise/shims`) first on `PATH`.
- No `omp` or `sqlite3`: it prints `omp-auth: <name> is not installed; agent.db not restored` and exits 0.
- When `~/.omp/agent/agent.db.synced` holds the snapshot's sha256, the database already is that snapshot (restored before, or taken here by `omp-auth-save`): no restore.
- Otherwise it decrypts and gunzips the snapshot into a temporary directory (`$XDG_RUNTIME_DIR`, else `$TMPDIR` or `/tmp`), saves the live database as `agent.db.pre-restore` (`sqlite3 .backup`), writes the snapshot over it (`sqlite3 .restore`, the backup API: a running omp keeps its connection), writes the hash to `agent.db.synced` and prints `omp-auth: restored <path>`. The temporary directory is removed on exit.
- On Linux, before the key step: without a display (`DISPLAY` and `WAYLAND_DISPLAY` empty, a server) and without `~/.local/share/keyrings/login.keyring`, it writes an empty `login.keyring` in gnome-keyring's unencrypted format (mode `0600`, directory `0700`), writes `default` (`login`) when missing, stops the user's running `gnome-keyring-daemon` so D-Bus starts one that loads it, and prints `omp-auth: created an unencrypted login keyring …`. That keyring opens without a password at every login; its items, omp's key among them, are stored in plain text. On a desktop the login keyring comes from the graphical login, and the script leaves it alone.
- Then it runs `chezmoi decrypt omp-credential-key.age | omp auth key -`, when that file exists. omp stores the key in the OS keyring (Keychain on macOS; on Linux the Secret Service, gnome-keyring, which D-Bus starts) and re-seals any row the key cannot open. If that fails (keyring locked, no D-Bus session), it prints a warning and exits 0.

## 44-tmux-images

Builds tmux with image support (Kitty graphics, sixel; see [tmux](tmux.md#images)) from the `~/.local/src/tmux` checkout of tmux master, an [external](externals.md), so `chezmoi update` pulls it and the next run rebuilds.

- No checkout: exits 0. `~/.local/share/tmux-images.rev` holds the checkout's `HEAD` and `~/.local/bin/tmux -V` runs: exits 0 without a build. A binary that no longer starts (a Homebrew library it links was removed) is rebuilt.
- Otherwise it extracts `HEAD` (`git archive`) into a temporary directory, so the checkout stays clean, and runs `sh autogen.sh`, `./configure --prefix=$HOME/.local --enable-images`, `make -j<cores>`, `make install`. On macOS it loads `brew shellenv` first. The build dependencies are in [`packages.yaml`](data.md#packagesyaml).
- Success: writes the commit to `tmux-images.rev` and prints `tmux-images: installed tmux next-<version> …`. Running servers keep their old binary until `tmux kill-server`.
- Failure: prints the last 20 lines of the build log and `warning: tmux-images: build failed; the installed tmux is unchanged`, and exits 0. It tries again on every apply.

## 45-tmux-plugins

Reads every `set -g @plugin '<owner>/<repo>[#branch]'` line of `${XDG_CONFIG_HOME:-~/.config}/tmux/tmux.conf`. For each plugin whose directory in `~/.config/tmux/plugins/` is missing, it runs `git clone --depth 1 --recursive --shallow-submodules` from `https://github.com/<owner>/<repo>` (or the full URL), on `#branch` if set. It exits 0 if `tmux.conf` is missing. It exits 1 and lists failed clones after it tries all plugins. tpm (`prefix U`) updates the plugins.

## 47-omniwm-icons

Runs [`omniwm-mono-icons`](scripts.md#omniwm-mono-icons), which renders the missing or outdated greyscale icons named by `workspaceBar.iconOverrides` in `dot_config/omniwm/settings.luau` into `~/.config/omniwm/icons/`. The hash covers only those entries, not the rest of the file, which OmniWM rewrites. Renders nothing off macOS.

## 50-stale-links

chezmoi does not remove a target whose source is gone, so a symlink to a deleted file stays. After every apply, the script removes each dangling link into the source directory in the top level of `$HOME`, `~/.config`, `~/.local/bin` and `~/.ssh`. It prints `removed stale link <path>` and removes directories that become empty.

## 90-topgrade

Exits at once unless `CHEZMOI_COMMAND=update`. It also exits when `UPDATE_DEFER_TOPGRADE` is set ([`update`](scripts.md#update) sets it). Otherwise it runs [`topgrade-run`](scripts.md#topgrade-run) in the foreground, which asks with `gum confirm` before starting topgrade in the same terminal. A failed topgrade step does not fail `chezmoi update`; answering No exits 0, Ctrl-C at the confirm exits 130. `chezmoi update --exclude=scripts` skips it.
