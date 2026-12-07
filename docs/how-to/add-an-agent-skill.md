# How to add or remove an agent skill

Every skill comes from [prdlk/skills](https://github.com/prdlk/skills). See [About agent skills](../explanation/agent-skills.md).

## Add or remove a skill

1. Add or remove the skill folder in prdlk/skills.
2. Commit and push.
3. To install it now, run `skills-sync --pull`. Otherwise the next `update` installs it on each machine.

Do not run `npx skills add <other-source>`. The next sync removes skills from other sources.

## Change the CLI version or targets

1. Edit `.chezmoidata/skills.yaml` (`cli`, `agents` or `source`). See [skills.yaml](../reference/data.md#skillsyaml).
2. Run `chezmoi apply`. The changed data runs [25-skills](../reference/chezmoi-scripts.md#25-skills) again.

## Pin prdlk/skills to a ref

Set `source` to `https://github.com/prdlk/skills/tree/<ref>`, then run `chezmoi apply`.

## Check the installed skills

```sh
ls ~/.agents/skills
jq '.skills | keys' ~/.local/state/skills/.skill-lock.json
```
