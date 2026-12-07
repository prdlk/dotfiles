# How to add an alias

## Add an alias for every shell

1. Open `.chezmoidata/aliases.yaml`.
2. Add an item to a section:

   ```yaml
   - { name: "gs", cmd: "git status" }
   ```

3. Run `chezmoi apply`. chezmoi renders `~/.config/shell/aliases.sh` (bash, zsh) and `~/.config/fish/conf.d/20-aliases.fish`.
4. Open a new shell, or run `exec fish`.

If the command uses a new binary, [add the package](add-a-package.md) in the same change.

## Add a fish-only alias

1. Open `dot_config/fish/conf.d/20-aliases.fish.tmpl`.
2. Add an item to the `$fish` list at the top, in the "Fish only" section:

   ```go-template
   (dict "name" "gs" "cmd" "git status")
   ```

3. Run `chezmoi apply`. The template writes the alias as a function, like the shared aliases.

## Add a bash and zsh extra

Add shell code that is not a plain alias (a function, a condition) at the end of `dot_config/shell/aliases.sh.tmpl`. Then run `chezmoi apply`.

Do not edit the rendered files. The next apply replaces them. For the current aliases, see [Aliases](../reference/aliases.md).
