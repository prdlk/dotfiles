# omp

The omp agent config in `~/.omp`, its provider credentials, and the omp install.

| | |
| --- | --- |
| Source | `dot_omp/` |
| Target | `~/.omp/` (symlinks) |
| Package | `github:can1357/oh-my-pi` in `packages.shared.mise`, installed by [15-tools](chezmoi-scripts.md#15-tools). It is not in the mise registry. |
| Credentials | `omp-credentials.json.age`, imported by [42-omp-auth](chezmoi-scripts.md#42-omp-auth) |
| Keys | [Shell key bindings](keybindings.md) |

## Managed files

Every file is a plain file, so each target is a symlink into the repo. omp writes its settings (`/settings`, `omp config set`) through the link into the repo. Commit those changes in `~/.local/share/chezmoi`.

| Source | Target | Content |
| --- | --- | --- |
| `dot_omp/marketplaces.json` | `~/.omp/marketplaces.json` | Plugin marketplaces |
| `dot_omp/plugins/` | `~/.omp/plugins/` | `package.json`, `bun.lock`, `omp-plugins.lock.json`, `installed_plugins.json`: the installed plugins |
| `dot_omp/private_agent/` | `~/.omp/agent/` (mode `0700`) | The agent config, below |

| File in `~/.omp/agent/` | Content |
| --- | --- |
| `AGENTS.md`, `RULES.md` | The global agent instructions and rules |
| `config.yml` | Settings. Theme: `omarchy` (dark and light). |
| `models.yml` | Custom providers (`ollama`) |
| `keybindings.yml` | omp key bindings |
| `mcp.json` | MCP servers: `context7`, `github`, `obscura`, `tmux`, `atuin` (`atuin mcp`), `fff` (`fff-mcp`) |
| `agents/prompt-optimizer.md` | A custom agent |
| `commands/*.md` | Slash commands |
| `extensions/*.ts` | Extensions, for example `workmux-status.ts` ([workmux](workmux.md)) |
| `themes/*.json` | `cyberdream`, `cherry-blossom`, `omarchy` |

## Not managed

chezmoi does not write or remove these paths:

- Runtime state: `~/.omp/agent/agent.db` (with the credentials), `sessions/`, `blobs/`, the other `*.db` files, caches and logs.
- `~/.omp/agent/skills/`: the agent skills from [25-skills](chezmoi-scripts.md#25-skills).
- `~/.omp/plugins/node_modules/` and `~/.omp/plugins/cache/`.
- `~/.omp/loops/`: private prompts. They stay on the disk of each machine.

## Credentials

`omp-credentials.json.age` at the repo root holds the output of `omp auth export`: API keys and OAuth logins, MCP OAuth logins included. It is age-encrypted to the chezmoi recipient. `.chezmoiignore.tmpl` ignores it, so it never becomes a file in `$HOME`.

| Step | Done by |
| --- | --- |
| Import on each machine with the age key | [42-omp-auth](chezmoi-scripts.md#42-omp-auth): `chezmoi decrypt` into `omp auth import -`. No plaintext file is written. |
| Save after `/login` or `/logout` | [`omp-auth-save`](scripts.md#omp-auth-save) |

`omp auth import` merges the credentials into `~/.omp/agent/agent.db`. A machine without the age key does not import them. For the procedure, see [Sync omp credentials](../how-to/manage-secrets.md#sync-omp-credentials). For the refresh-token risk, see [omp credentials](../explanation/secrets.md#omp-credentials).
