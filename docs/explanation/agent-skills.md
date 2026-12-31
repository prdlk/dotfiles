# About agent skills

An agent skill is a folder with a `SKILL.md` file: frontmatter (`name`, `description`), then instructions. Coding agents load a skill when a task needs it.

## One source

Every skill comes from one repo, [prdlk/skills](https://github.com/prdlk/skills). It groups its skills into per-scope plugins (`plugins/<group>/skills/<name>`: `core`, `engineering`, `cloudflare`, …). This repo does not keep a copy and does not list the skills; `skills.yaml` lists the groups a machine gets. [`skills-sync`](../reference/scripts.md#skills-sync) installs those groups twice: with the Skills CLI (`npx skills`) for the agent directories, and as omp marketplace plugins (`<group>@prdlk`). It removes skills and plugins of other groups and other sources.

Why one source:

- Every machine and every agent gets the same skills.
- A skill changes in one place. The next sync takes the change to every machine.
- prdlk/skills vendors and patches the upstream skills itself (its "Sync skills" workflow). So nothing here updates a skill from its upstream, and topgrade's `skills` and `github_cli_skills` steps are off.

A skill that you install with `npx skills add <other>` goes away at the next sync, and so does a group that `skills.yaml` does not list. Add the skill to prdlk/skills, or install the group per project (`omp plugin install <group>@prdlk --scope project`).

## Why groups

The repo has over 100 skills, and every installed skill's description costs context in every session. A machine installs only its everyday groups (`core`, `engineering`, `brain`, `orchestration`, `browser`, `leaf`, `devtools`, `desktop`). Project-specific groups such as `cloudflare` or `neon` stay in the marketplace until a project needs them.

## Why omp gets plugins too

omp installs each group as a marketplace plugin, which also brings the group's slash commands (`/core:build-new-skill`, `/desktop:omarchy-plugin`). The groups declare no version, so `omp plugin upgrade` without a name never updates them. `skills-sync` reinstalls a group when the marketplace's copy differs from the installed one.

## Two agent directories, one copy

The CLI installs to the `universal` target `~/.agents/skills` (read by Codex, Gemini CLI, OpenCode, Zed, …) and to `~/.claude/skills`. Each `~/.claude/skills/<name>` is a relative symlink to `../../.agents/skills/<name>`, so both agents read the same files.

## When the sync runs

- `chezmoi apply`, through [25-skills](../reference/chezmoi-scripts.md#25-skills), when `skills.yaml` or the sync script changes.
- topgrade, on every upgrade, with `--pull`. `--pull` first fast-forwards the local prdlk/skills checkout in `~/Code`, where skill-builder links new skills.

Before that, topgrade runs `skillsync --yes`. It reports skills that exist only on this machine. Moving one into the repo needs a group, so only `skillsync` on a terminal (it asks) or `skillsync --yes --group <group>` moves it.

A failed sync exits 1, so chezmoi tries again on the next apply, and topgrade reports the step as failed. A failed install removes nothing.

## Skills from packages

On Omarchy, packages install some skills (`omarchy`, `omarchy-app`, `diagnose-crash`, `terminal-browser`). They are not in the CLI lock file, so the sync does not touch them.

## Agent CLIs

The repo installs only omp (a global mise tool). `ai` and [`pick agents`](../reference/pick.md#agents) start any agent CLI that is on `PATH`. The omp keys are in [Shell key bindings](../reference/keybindings.md). Claude Code (`~/.claude`) is not configured here. omp's config is local in this repo (`dot_omp`, see [omp](../reference/omp.md)).
