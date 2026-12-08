# About agent skills

An agent skill is a folder with a `SKILL.md` file: frontmatter (`name`, `description`), then instructions. Coding agents load a skill when a task needs it.

## One source

Every skill comes from one repo, [prdlk/skills](https://github.com/prdlk/skills). This repo does not keep a copy and does not list the skills. [`skills-sync`](../reference/scripts.md#skills-sync) installs every skill in prdlk/skills with the Skills CLI (`npx skills`), and removes skills that came from another source.

Why one source:

- Every machine and every agent gets the same skills.
- A skill changes in one place. The next sync takes the change to every machine.
- prdlk/skills vendors and patches the upstream skills itself (its "Sync skills" workflow). So nothing here updates a skill from its upstream, and topgrade's `skills` and `github_cli_skills` steps are off.

A skill that you install with `npx skills add <other>` goes away at the next sync. Add it to prdlk/skills instead.

## Two agent directories, one copy

The CLI installs to the `universal` target `~/.agents/skills` (read by Codex, Gemini CLI, OpenCode, Zed, …) and to `~/.claude/skills`. Each `~/.claude/skills/<name>` is a relative symlink to `../../.agents/skills/<name>`, so both agents read the same files.

## When the sync runs

- `chezmoi apply`, through [25-skills](../reference/chezmoi-scripts.md#25-skills), when `skills.yaml` or the sync script changes.
- topgrade, on every upgrade, with `--pull`. `--pull` first fast-forwards the local prdlk/skills checkout in `~/Code`, where skill-builder links new skills.

A failed sync exits 1, so chezmoi tries again on the next apply, and topgrade reports the step as failed. A failed install removes nothing.

## Skills from packages

On Omarchy, packages install some skills (`omarchy`, `omarchy-app`, `diagnose-crash`, `terminal-browser`). They are not in the CLI lock file, so the sync does not touch them.

## Agent CLIs

The repo installs only omp (a global mise tool). `ai` and [`pick agents`](../reference/pick.md#agents) start any agent CLI that is on `PATH`. The omp keys are in [Shell key bindings](../reference/keybindings.md). Claude Code (`~/.claude`) is not configured here. omp's config is local in this repo (`dot_omp`, see [omp](../reference/omp.md)).
