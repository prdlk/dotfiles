# How to add or remove an agent skill

Every skill comes from [prdlk/skills](https://github.com/prdlk/skills). See [About agent skills](../explanation/agent-skills.md).

## Add or remove a skill

1. Add or remove the skill folder in prdlk/skills, under `plugins/<group>/skills/<name>` (or run `/core:build-new-skill` in omp, which asks for the group).
2. Commit and push.
3. To install it now, run `skills-sync --pull`. Otherwise the next `update` installs it on each machine whose `skills.yaml` lists the group.

A skill that already exists only on this machine: run `skillsync`. It asks for a group, then commits and pushes the skill.

Do not run `npx skills add <other-source>`. The next sync removes skills from other sources and other groups.

## Install another group

1. Add the group to `groups` in `.chezmoidata/skills.yaml`. See [skills.yaml](../reference/data.md#skillsyaml).
2. Run `chezmoi apply`. [25-skills](../reference/chezmoi-scripts.md#25-skills) installs the group for the agents and as an omp plugin.

For one project only, leave `skills.yaml` alone and run `omp plugin install <group>@prdlk --scope project` in the project.

## Change the CLI version or targets

1. Edit `.chezmoidata/skills.yaml` (`cli`, `agents` or `source`). See [skills.yaml](../reference/data.md#skillsyaml).
2. Run `chezmoi apply`. The changed data runs [25-skills](../reference/chezmoi-scripts.md#25-skills) again.

## Pin prdlk/skills to a ref

Set `source` to `https://github.com/prdlk/skills/tree/<ref>`, then run `chezmoi apply`.

## Check the installed skills

```sh
ls ~/.agents/skills
jq '.skills | keys' ~/.agents/.skill-lock.json
omp plugin list
```
