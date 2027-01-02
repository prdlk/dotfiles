# Source layout

The files in the repo, the chezmoi name prefixes, and the ignore rules.

The repo is the chezmoi source directory `~/.local/share/chezmoi`. Remote: [prdlk/dotfiles](https://github.com/prdlk/dotfiles) (`git@github.com:prdlk/dotfiles.git`), branch `main`.

## Tree

```text
.chezmoi.toml.tmpl          config template, rendered by chezmoi init
.chezmoitemplates/          age-key, age-key-check.sh, github-access, host-accent, os-family
.chezmoidata/               aliases, externals, packages, skills, user (.yaml)
.chezmoiexternal.toml       nvim, tpm, tmux-palette-plugin
.chezmoiignore.tmpl         ignore rules
.chezmoiremove              retired targets
.chezmoiscripts/            every run_ script
dot_bashrc, dot_zshrc, dot_gitconfig.tmpl
dot_omp/                    omp config: create_marketplaces.json.tmpl, plugins/, private_agent/
private_dot_ssh/            encrypted ssh config and key pair
private_dot_gnupg/          encrypted GPG secret keys
private_dot_atuin/          atuin config, themes and encrypted sync key
dot_config/                 bash bat fish gh gh-dash ghostty go lazydocker lazygit
                            shell starship.toml.tmpl starship-ssh.toml.tmpl
                            mise/conf.d omniwm tern tmux tmux-palette
                            topgrade.toml.tmpl workmux yazi zsh
dot_local/bin/              scripts for every shell
private_Library/            macOS: Application Support/Tern, links to dot_config/tern
key.txt.age                 the age identity, encrypted with the master password
omp-agent.db.gz.age         omp's agent.db (with its credentials), gzipped, age-encrypted
omp-credential-key.age      omp's credential key (omp auth key), age-encrypted
install.sh                  bootstrap script
docs/, AGENTS.md, README.md
```

| Path | Target | Reference |
| --- | --- | --- |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | [Init](init.md) |
| `.chezmoitemplates/` | — | [os-family](platforms.md#os-family), [host-accent](data.md#useryaml), [age-key](../explanation/secrets.md#machines-without-the-password) |
| `.chezmoidata/` | Template data | [Data files](data.md) |
| `.chezmoiexternal.toml`, `.chezmoiexternals/` (none at the moment) | Git checkouts in `$HOME` | [Externals](externals.md) |
| `.chezmoiscripts/` | — | [chezmoi scripts](chezmoi-scripts.md) |
| `dot_omp/` | `~/.omp/` | [omp](omp.md) |
| `omp-agent.db.gz.age`, `omp-credential-key.age` | — (restored into `~/.omp/agent/agent.db`) | [omp](omp.md#credentials) |
| `dot_config/` | `~/.config/` | The tool pages in this section |
| `dot_local/bin/` | `~/.local/bin/` | [Scripts](scripts.md) |
| `install.sh` | — | [install.sh](init.md#installsh) |

chezmoi ignores every source entry whose name starts with `.` (`.claude/`, `.gitignore`), so those stay in the repo only.

## Name prefixes

| Source form | Meaning | Example |
| --- | --- | --- |
| `dot_` | Target name starts with `.` | `dot_config` → `~/.config` |
| `private_` | Target mode `0600` / `0700` | `private_dot_atuin/private_config.toml` |
| `executable_` | Target has the executable bit | Every file in `dot_local/bin/` |
| `encrypted_` … `.age` | age-encrypted; decrypted on apply | `private_dot_ssh/encrypted_private_config.age` |
| `symlink_`, `empty_` | Symlink target / keep when empty | Not used |
| `.tmpl` | Go template, rendered with chezmoi data | `dot_gitconfig.tmpl` |
| `run_` + `once_` / `onchange_` + `before_` / `after_` | Script and its schedule | [chezmoi scripts](chezmoi-scripts.md) |

Prefixes stack in chezmoi's fixed order, for example `private_dot_foo`. With `mode = "symlink"`, a plain file becomes a symlink into the source. A template, `private_`, `executable_` or `encrypted_` file becomes a real file. See [Symlink mode](../explanation/symlink-mode.md).

## .chezmoiignore.tmpl

Patterns match target paths relative to `$HOME`. chezmoi does not write or remove a matching target.

| Pattern | Condition | Reason |
| --- | --- | --- |
| Each `privateExternals` path (none at the moment) | No GitHub HTTPS credentials (`github-access` template) | The clone would fail and stop the apply |
| `README.md`, `CLAUDE.md`, `AGENTS.md`, `docs` | Always | Repo documents |
| `install.sh` | Always | Bootstrap script, run from GitHub or the checkout |
| `key.txt.age` | Always | Init decrypts it to `~/.config/chezmoi/key.txt` |
| `omp-agent.db.gz.age`, `omp-credential-key.age` | Always | [42-omp-auth](chezmoi-scripts.md#42-omp-auth) restores them into omp |
| Target of every `encrypted_` and `create_encrypted_` source file | No usable age key (`age-key` template) | Apply cannot decrypt them. See [Master password](init.md#master-password). |
| `.atuin/data/key` | `~/.local/share/atuin` exists and `~/.atuin/data` does not | atuin still uses that legacy data dir; writing the key would create `~/.atuin/data` and hide it. See [atuin](atuin.md). |
| `.local/bin/hermes` | On goliath | goliath has the real `hermes` at that path |
| Each path from `data.replace` with value `false` | Always | Existing configs kept at init. See [Existing configs](init.md#existing-configs). |
| `.config/tmux-palette/theme.json` | `omarchy` on `PATH` | The desktop layer links it |
| `.config/ghostty/keybinds-linux` / `.config/ghostty/keybinds-macos` | macOS / every other OS | Ghostty's chords per OS. See [Ghostty](ghostty.md#keybindings). |
| `.config/ghostty/macos` | Not macOS | Ghostty's macOS-only settings (font, native window frame). See [Ghostty](ghostty.md). |
| `.config/omniwm`, `.config/omniwm/**` | Not macOS | The macOS window manager. See [OmniWM](omniwm.md). |
| `.config/tern`, `.config/tern/**` | macOS | Tern reads `~/Library/Application Support/Tern` there. See [Tern](tern.md). |
| `Library`, `Library/**` | Not macOS | macOS-only paths (Tern's config links) |
| `.config/lazygit/.omc/**` | Always | Tool state in the lazygit directory |
| `.config/tmux/plugins/**` except `tpm`, `tmux-palette-plugin` | Always | Plugins from [45-tmux-plugins](chezmoi-scripts.md#45-tmux-plugins) or tpm. The two exceptions are externals. |
| `.config/fish/fish_variables` | Always | fish universal variables, written at runtime |
| `.config/nvim/lazy-lock.json`, `.config/nvim/.git/**`, `.config/nvim/.omc/**`, `.config/nvim/.understand-anything/**` | Always | State in the nvim external |
| `.config/mise/config.toml` | Always | Local to each machine (`mise use -g` writes it). `conf.d/dotfiles.toml` is managed. |

`.gitignore` covers the source side: `dot_config/lazygit/dot_omc`, `dot_config/fish/fish_variables` and `__pycache__/` are never committed.

## .chezmoiremove

`.chezmoiremove` lists targets that this repo wrote as real files or clones and no longer manages. Examples: retired `~/.local/bin` scripts (such as `dotup`), `~/.config/yazi.toml`, a retired bat syntax clone, the old atuin config `~/.config/atuin/config.toml` (moved to `~/.atuin`). chezmoi removes these targets on apply. Retired plain files were symlinks; [50-stale-links](chezmoi-scripts.md#50-stale-links) removes those.
