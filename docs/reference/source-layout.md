# Source layout

The files in the repo, the chezmoi name prefixes, and the ignore rules.

The repo is the chezmoi source directory `~/.local/share/chezmoi`. Remote: [prdlk/dotfiles](https://github.com/prdlk/dotfiles) (`git@github.com:prdlk/dotfiles.git`), branch `main`.

## Tree

```text
.chezmoi.toml.tmpl          config template, rendered by chezmoi init
.chezmoitemplates/          age-key, github-access, host-accent, os-family, pass-ready,
                            prad-codes-access
.chezmoidata/               aliases, externals, packages, skills, user (.yaml)
.chezmoiexternal.toml       nvim, tpm, tmux-palette-plugin
.chezmoiexternals/          password-store.toml
.chezmoiignore.tmpl         ignore rules
.chezmoiremove              retired targets
.chezmoiscripts/            every run_ script
dot_bashrc, dot_zshrc, dot_gitconfig.tmpl
dot_omp/                    omp config: marketplaces.json, plugins/, private_agent/
private_dot_ssh/            ssh config and key pair, rendered from pass
private_dot_gnupg/          encrypted GPG secret keys, gpg-agent.conf, scdaemon.conf
private_dot_atuin/          atuin config, themes and the sync key (from pass)
dot_config/                 bash bat fish gh gh-dash go lazydocker lazygit shell
                            starship.toml.tmpl tmux tmux-palette topgrade.toml.tmpl
                            workmux yazi zsh
dot_local/bin/              scripts for every shell
key.txt.age                 the age identity, encrypted with the master password
install.sh                  bootstrap script
docs/, AGENTS.md, README.md
```

| Path | Target | Reference |
| --- | --- | --- |
| `.chezmoi.toml.tmpl` | `~/.config/chezmoi/chezmoi.toml` | [Init](init.md) |
| `.chezmoitemplates/` | — | [os-family](platforms.md#os-family), [host-accent](data.md#useryaml), [age-key](../explanation/secrets.md#the-master-password), [pass-ready](ssh-and-gpg.md#pass-ready), `github-access` and `prad-codes-access` (below) |
| `.chezmoidata/` | Template data | [Data files](data.md) |
| `.chezmoiexternal.toml`, `.chezmoiexternals/` | Git checkouts in `$HOME` | [Externals](externals.md) |
| `.chezmoiscripts/` | — | [chezmoi scripts](chezmoi-scripts.md) |
| `dot_omp/` | `~/.omp/` | [omp](omp.md) |
| `private_dot_ssh/`, `private_dot_gnupg/` | `~/.ssh/`, `~/.gnupg/` | [SSH and GPG](ssh-and-gpg.md) |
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
| `encrypted_` … `.age` | age-encrypted; decrypted on apply | `private_dot_gnupg/private_openpgp-revocs.d/encrypted_private_<fingerprint>.rev.age` |
| `create_` | Written only when the target is missing | `private_dot_atuin/private_data/create_private_key.tmpl` |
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
| Target of every `encrypted_` source file | No usable age key (`age-key` template) | Apply cannot decrypt them. See [Master password](init.md#master-password). |
| `.password-store` | `data.secrets` is false, or git has no HTTPS credentials for prad.codes (`prad-codes-access` template) | The store is not wanted, or its clone would fail. See [Password store](ssh-and-gpg.md#password-store). |
| `.config/fish/conf.d/secrets.fish`, `.ssh/id_ed25519`, `.ssh/id_ed25519.pub`, `.ssh/config`, `.atuin/data/key` | [`pass-ready`](ssh-and-gpg.md#pass-ready) is not `yes` | Rendered from pass; apply never calls a `pass` that would fail |
| `.atuin/data/key` | `~/.local/share/atuin` exists and `~/.atuin/data` does not | atuin still uses that legacy data dir; writing the key would create `~/.atuin/data` and hide it. See [atuin](atuin.md). |
| `.local/bin/hermes` | On goliath | goliath has the real `hermes` at that path |
| Each path from `data.replace` with value `false` | Always | Existing configs kept at init. See [Existing configs](init.md#existing-configs). |
| `.config/tmux-palette/theme.json` | `omarchy` on `PATH` | The desktop layer links it |
| `.config/lazygit/.omc/**` | Always | Tool state in the lazygit directory |
| `.config/tmux/plugins/**` except `tpm`, `tmux-palette-plugin` | Always | Plugins from [45-tmux-plugins](chezmoi-scripts.md#45-tmux-plugins) or tpm. The two exceptions are externals. |
| `.config/fish/fish_variables` | Always | fish universal variables, written at runtime |
| `.config/nvim/lazy-lock.json`, `.config/nvim/.git/**`, `.config/nvim/.omc/**`, `.config/nvim/.understand-anything/**` | Always | State in the nvim external |
| `.config/mise`, `.config/mise/**` | Always | mise versions are local to each machine |

`.gitignore` covers the source side: `dot_config/lazygit/dot_omc`, `dot_config/fish/fish_variables` and `__pycache__/` are never committed.

## .chezmoiremove

`.chezmoiremove` lists targets that this repo wrote as real files or clones and no longer manages. Examples: retired `~/.local/bin` scripts (such as `dotup`), `~/.config/yazi.toml`, a retired bat syntax clone, the old atuin config `~/.config/atuin/config.toml` (moved to `~/.atuin`). Without Omarchy, it also removes `~/.local/bin/ghostty-ssh` and `ghostty-tmux` (they moved to the desktop layer). chezmoi removes these targets on apply. Retired plain files were symlinks; [50-stale-links](chezmoi-scripts.md#50-stale-links) removes those.
