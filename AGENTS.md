# AGENTS.md

Cross-platform chezmoi dotfiles: a self-contained developer environment (shells, editors, tmux, TUI tools) for Arch, macOS and Ubuntu. Remote: `https://github.com/prdlk/dotfiles` (`git@github.com:prdlk/dotfiles.git`, public), branch `main`.

Location: `~/.local/share/chezmoi`, chezmoi's default source directory: one working tree that chezmoi reads and that you commit from.

`mode = "symlink"`: plain files in `$HOME` are symlinks into this repo, so editing `~/.config/foo/bar` edits `dot_config/foo/bar` directly. Templates (`*.tmpl`), `private_`, `executable_` targets are rendered copies — edit the source, then `chezmoi apply`.

The Omarchy desktop layer (Hyprland, Waybar, uwsm, vicinae, fontconfig, mimeapps, systemd user units, `omarchy-*` scripts, `~/.config/omarchy`, the kitty terminal, desktop packages, and its `chezmoi-desktop` wrapper) is **not** here: it is the second chezmoi source [os/envfiles](https://prad.codes/os/envfiles) at `~/.local/share/envfiles`, installed by its own `install.sh` and applied with `chezmoi-desktop`. This repo stays shell-only, plus the Ghostty config (`dot_config/ghostty`, `ghostty-tmux`, `ghostty-ssh`), the tmux host on Linux and macOS, and the macOS window manager OmniWM (`dot_config/omniwm`, the Umbriel session's counterpart, applied on macOS only): nothing here clones, applies or calls the desktop layer, so a desktop failure never breaks `chezmoi apply`. Anything that only makes sense on Omarchy/Hyprland goes there; read its AGENTS.md before editing it.

## The three commands

- `chezmoi init` sets up a machine: clones this repo and asks every question up front (master password, Install `full`/`slim`, replace configs in the way of an external), writing `~/.config/chezmoi/chezmoi.toml`; its last step makes fish the login shell (installs fish if missing, `chsh`; silent when already done). `chezmoi init --apply` does both. On a machine without chezmoi, the repo-root `install.sh` installs chezmoi into `~/.local/bin`, then runs `chezmoi init --apply` (`docs/reference/init.md`).
- `chezmoi apply` installs the tools (`10-packages`, `15-tools`, `20-gh-extensions`, `25-skills`, `35-yazi-plugins`, …) and links the configs; it clones missing externals but never pulls them and never upgrades packages.
- `chezmoi update` pulls this repo, applies, syncs every external (`05-externals`) and runs topgrade last, in the same terminal (`90-topgrade` → `~/.local/bin/topgrade-run`, config `dot_config/topgrade.toml.tmpl`).
- `update` (`dot_local/bin/executable_update`) is the machine-wide one: every chezmoi layer (`chezmoi`, then each `~/.local/bin/chezmoi-*` wrapper), then topgrade once (it sets `UPDATE_DEFER_TOPGRADE=1` so `90-topgrade` skips), then reloads tmux and Ghostty. `update --apply` applies every layer without pulling or upgrading.

Config lives in two places. Check which one before editing.

## 1. Local (this repo)

`dot_*` trees committed here. Edit in place, commit here. Docs are in `docs/`, split by the Diataxis types: `docs/tutorials/`, `docs/how-to/` (task recipes), `docs/reference/` (facts: one page per tool, script set and data file) and `docs/explanation/` (design), routed from `docs/README.md`. When behavior changes, update the matching `docs/reference/` page, and the how-to or explanation page that covers it; keep each fact in one place.

- Never edit a rendered copy of a `.tmpl`; edit the `.tmpl` and run `chezmoi apply <path>`.
- Scripts: `.chezmoiscripts/run_*`. Data: `.chezmoidata/*.yaml` (packages, aliases, skills).
- Ignore rules: `.chezmoiignore.tmpl`. Repo docs (`AGENTS.md`, `README.md`, `docs/`) are listed there so they never land in `$HOME`.
- No machine roles: what differs per machine is decided by OS (`.chezmoi.os`, `.chezmoi.osRelease.id`) and, for the desktop layer, by Omarchy being installed.
- Every config here must work on Arch, macOS and Ubuntu, or be gated on `.chezmoi.os` in `.chezmoiignore.tmpl` / the script.
- omp (`~/.omp`): its config is local here (`dot_omp/private_agent/`: `config.yml`, `models.yml`, `mcp.json`, extensions, themes, …) and edits made through omp (`/settings`, `omp config set`) write through the links into this repo. Its provider credentials (API keys, OAuth logins) live in `~/.omp/agent/agent.db`, kept here as `omp-agent.db.gz.age` (the age-encrypted, gzipped database snapshot) plus `omp-credential-key.age` (omp's OS-keyring key for its sealed rows); `run_onchange_after_42-omp-auth` restores them with the master password's key. After a `/login` or `/logout`, run `omp-auth-save` and commit both files. Never commit a plaintext `agent.db` or `omp auth export`.

## 2. Externals (`.chezmoiexternals/*.toml`, `.chezmoiexternal.toml`)

`git-repo` externals (both files are current chezmoi features). None sets `refreshPeriod`: `chezmoi apply` clones a missing one and never pulls. `chezmoi update` syncs all of them: `.chezmoiscripts/run_before_05-externals.sh.tmpl` runs `git pull --ff-only --no-rebase` (each `pull.args`) in every checkout and prints `<target>: <old>..<new>` for one that moved. The source tree holds nothing for these — only the `.toml`.

|Target|Repo|Declared in|
|---|---|---|
|`~/.config/nvim`|prdlk/nvim|`.chezmoiexternal.toml`|
|`~/.config/tmux/plugins/tpm`|tmux-plugins/tpm|`.chezmoiexternal.toml`|
|`~/.config/tmux/plugins/tmux-palette-plugin`|prdlk/tmux-palette-plugin|`.chezmoiexternal.toml` (fork)|
|`~/.local/src/tmux`|tmux/tmux (master)|`.chezmoiexternal.toml`; `44-tmux-images` builds it with images into `~/.local`|

These stay on their GitHub URLs; they are separate repos, not part of this one. tmux (`dot_config/tmux`), tmux-palette (`dot_config/tmux-palette`) and Ghostty (`dot_config/ghostty`) are local files here, not externals. kitty lives in the desktop layer.

Editing: `cd ~/.config/<app>` (the live checkout), edit, commit, push there. Nothing to commit in this repo. Do not `chezmoi add` these paths.

Local working copies under `~/Code/github.com/prdlk/<app>` are ordinary clones of the same repos; `~/.config/<app>` is the one chezmoi manages and the one tools read.

Pulling a remote change: `chezmoi update` (all externals), or `git pull` in the checkout; `chezmoi apply --refresh-externals ~/.config/<app>` pulls one through chezmoi. `--ff-only` means a diverged local checkout stays put (with a warning under `chezmoi update`) — commit or stash first.

## Moving a config out to an external

1. Create the repo, copy the files (strip chezmoi prefixes; a `symlink_x` file becomes a real symlink), commit, push.
2. Add `.chezmoiexternals/<app>.toml` with one `git-repo` entry like those in `.chezmoiexternal.toml` (no `refreshPeriod`); a private repo also goes in `privateExternals` in `.chezmoidata/externals.yaml`.
3. `git rm -r dot_config/<app>`; drop any `<app>`-specific lines from `.chezmoiignore.tmpl` / `.gitignore`.
4. `mv ~/.config/<app> /tmp/bak && chezmoi apply --force ~/.config/<app>`; diff against the repo, then delete the backup.
5. Update `docs/` (the tool's page in `docs/reference/`, `docs/reference/externals.md`, `docs/reference/source-layout.md`) and any alias pointing at the old source path (`.chezmoidata/aliases.yaml`, which also renders fish's `20-aliases.fish.tmpl`; fish-only aliases are in that template). The full procedure is `docs/how-to/work-with-externals.md`.

Moving one back in is the reverse: copy the tracked files into `dot_config/<app>` (with `executable_` prefixes), `git rm` the `.toml`, move the checkout's `.git` aside, `chezmoi apply --force ~/.config/<app>`.

## Packages: everything the configs call

`.chezmoidata/packages.yaml` is the install manifest: every tool this repo configures, and everything its configs call from aliases, key bindings, palette items and openers (yazi's previewers and `mpv`, `eza` for `ls`, …), plus what the install scripts themselves use. Everything in it is installed by `chezmoi apply`, except that `chezmoi init`'s Install choice `slim` (servers) skips the `packages.mise` entries with `full: true` (the cargo crates, and rustup); there is no per-package picker. When a config starts calling a new binary, declare it in the same change. Terminals and desktop apps belong to the desktop layer's manifest; the exception is Ghostty's macOS cask, since its config lives here.

`packages.mise` is the default for every CLI tool, on every OS: one entry per tool, rendered into `~/.config/mise/conf.d/dotfiles.toml` (`dot_config/mise/conf.d/dotfiles.toml.tmpl`) at `"latest"`, installed by `mise install` in `15-tools`, upgraded by topgrade's `mise` step (`omarchy update`'s `mise up` on Omarchy). `~/.config/mise/config.toml` stays local (`mise use -g`) and overrides it.

|Key|Meaning|
|---|---|
|`tool`|registry short name or backend spec (`aqua:owner/repo`, `github:owner/repo`, `cargo:<crate>`)|
|`options`|backend options (`github:` `matching`, `bin`)|
|`os`|mise `os` list when the tool has no build for every OS; `packages.tools` covers the rest|
|`full`|`true`: full install only (`slim` skips it)|
|`replaces`|`brew` / `aur` packages an earlier manifest installed; `15-tools` removes them once mise has the tool|

`packages.tools` is only what mise does not install (system libraries, build tools, fish, fonts, casks, what the scripts need before mise): one entry per package, saying how each OS gets it (`10-packages`).

|Key|Used on|Installed by|
|---|---|---|
|`arch`|Arch|pacman, only names no installed package provides (`pacman -T`)|
|`aur`|Arch|`yay` or `paru` (yay bootstrapped if neither exists)|
|`brew` / `cask`|macOS|Homebrew formula / cask (Homebrew bootstrapped if missing)|
|`apt`|Ubuntu|`apt-get install`|

A key left out means the tool is not installed on that OS. Verify names before committing: `mise registry <tool>`, `pacman -Si` / the AUR RPC (`https://aur.archlinux.org/rpc/v5/info?arg[]=<pkg>`), `https://formulae.brew.sh/api/formula/<name>.json` (or `cask/`), `https://packages.ubuntu.com/noble/<pkg>`.

|Key|Installed by|When|
|---|---|---|
|`shared.gh_extensions`|`20-gh-extensions` (fish script, so fish config is sourced)|every OS|

CLIs that mise can install go in `packages.mise`, not a curl installer (cargo crates as `cargo:<crate>` with `full: true`); `15-tools` curl-installs only atuin, rustup (full install) and mise itself where it is missing (always on Ubuntu, `https://mise.run`). Desktop-only packages (Wayland utilities, GUI apps) belong in os/envfiles.

## Verify

- `chezmoi diff` empty after apply.
- `chezmoi managed | grep <app>` shows the target.
- Externals: `git -C ~/.config/<app> status -sb` clean and tracking `origin/main`.
- Ubuntu: `docker run --rm -it ubuntu:24.04` with this repo mounted, `chezmoi init --apply` inside.
