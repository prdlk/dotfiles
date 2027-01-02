# omp

The omp agent config in `~/.omp`, its provider credentials, and the omp install.

| | |
| --- | --- |
| Source | `dot_omp/` |
| Target | `~/.omp/` (symlinks) |
| Package | `github:can1357/oh-my-pi` in [`packages.mise`](data.md#packagesmise), installed by [15-tools](chezmoi-scripts.md#15-tools). It is not in the mise registry. |
| Credentials | `omp-agent.db.gz.age` and `omp-credential-key.age`, restored by [42-omp-auth](chezmoi-scripts.md#42-omp-auth) |
| Keys | [Shell key bindings](keybindings.md) |

## Managed files

Most files are plain files, so each target is a symlink into the repo. omp writes its settings (`/settings`, `omp config set`) through the link into the repo. Commit those changes in `~/.local/share/chezmoi`.

The plugin registries are `create_` files: chezmoi writes them only on a machine that has none. omp rewrites them by replacing the file (every marketplace update, install or upgrade), which would break a symlink and leave chezmoi asking to overwrite omp's state. The prdlk plugin groups are declared in [`skills.yaml`](data.md#skillsyaml) and installed by [`skills-sync`](scripts.md#skills-sync).

| Source | Target | Content |
| --- | --- | --- |
| `dot_omp/create_marketplaces.json.tmpl` | `~/.omp/marketplaces.json` | Plugin marketplaces (written once; catalog paths under `.chezmoi.homeDir`) |
| `dot_omp/plugins/` | `~/.omp/plugins/` | `package.json`, `bun.lock`; `create_installed_plugins.json.tmpl` (install paths under `.chezmoi.homeDir`) and `create_private_omp-plugins.lock.json` (written once): the installed plugins |
| `dot_omp/private_agent/` | `~/.omp/agent/` (mode `0700`) | The agent config, below |

| File in `~/.omp/agent/` | Content |
| --- | --- |
| `AGENTS.md`, `RULES.md` | The global agent instructions and rules |
| `config.yml` | Settings. Theme: `omarchy` (dark and light). The prompt has no autocomplete: `spelling.autocomplete: off` (word completion), `composer.predictions: false` (next-message ghost text), `emojiAutocomplete: false`. |
| `models.yml` | Custom providers (`ollama`) |
| `keybindings.yml` | omp key bindings |
| `mcp.json` | MCP servers: `context7`, `github`, `obscura`, `tmux`, `atuin` (`atuin mcp`), `fff` (`fff-mcp`) |
| `agents/prompt-optimizer.md` | A custom agent |
| `commands/*.md` | Slash commands |
| `extensions/*.ts` | Extensions, for example `external-editor.ts` (`Ctrl+E`) |
| `themes/*.json` | `cyberdream`, `cherry-blossom`, `omarchy` |

## Not managed

chezmoi does not write or remove these paths:

- Runtime state: `sessions/`, `blobs/`, the other `*.db` files, caches and logs. `agent.db` (with the credentials) is not a link either: [42-omp-auth](chezmoi-scripts.md#42-omp-auth) restores it from a snapshot, below.
- `~/.omp/agent/skills/`: the agent skills from [25-skills](chezmoi-scripts.md#25-skills).
- `~/.omp/plugins/node_modules/` and `~/.omp/plugins/cache/`.
- `~/.omp/loops/`: private prompts. They stay on the disk of each machine.

## Credentials

`omp-agent.db.gz.age` at the repo root holds a snapshot of `~/.omp/agent/agent.db`, gzipped: API keys and OAuth logins, MCP OAuth logins included, plus omp's usage history and caches. `omp-credential-key.age` holds `omp auth key`, the OS-keyring key that seals the database's encrypted rows. Both are age-encrypted to the chezmoi recipient. `.chezmoiignore.tmpl` ignores them, so they never become files in `$HOME`.

| Step | Done by |
| --- | --- |
| Restore on each machine with the age key | [42-omp-auth](chezmoi-scripts.md#42-omp-auth): `sqlite3 .restore` of the decrypted snapshot over `agent.db` (the old one kept as `agent.db.pre-restore`), then `omp auth key -` |
| Save after `/login` or `/logout` | [`omp-auth-save`](scripts.md#omp-auth-save) |

The restore replaces the whole database. A machine without the age key does not restore it. For the procedure, see [Sync omp credentials](../how-to/manage-secrets.md#sync-omp-credentials). For the refresh-token risk, see [omp credentials](../explanation/secrets.md#omp-credentials).
