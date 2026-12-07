# About symlink mode

`.chezmoi.toml.tmpl` sets `mode = "symlink"`. This page tells what that changes, and why the repo has scripts to support it.

## Links and copies

In the default mode, chezmoi copies each file into `$HOME`. To change a file, you edit the source and apply. In symlink mode, `chezmoi apply` makes each plain file a symlink into the source tree. Then `~/.config/tmux/tmux.conf` and `dot_config/tmux/tmux.conf` are the same file.

| Source kind | Target | Edit |
| --- | --- | --- |
| Plain file | Symlink | Edit in place. `git status` in the repo shows the change at once. |
| Template (`.tmpl`) | Rendered copy | Edit the source (`chezmoi edit <target>`), then apply. An edit to the copy is lost on the next apply. |
| `private_`, `executable_` | Copy | Edit in place, then `chezmoi re-add <target>`. Or edit the source and apply. |
| `encrypted_` | Decrypted copy | `chezmoi edit <target>` |

The main advantage is speed: most config changes need no `chezmoi add` and no apply. Aliases such as `e.f` and `,,` open the source tree directly, and that is the same as an edit of the live config.

## Costs, and the scripts that pay them

Symlink mode has three side effects.

1. **Tools write into the repo.** A tool that writes next to its config writes through the link into the source tree. `.chezmoiignore.tmpl` and `.gitignore` keep the known state files out: `fish_variables`, lazygit `.omc`, tmux plugins, `__pycache__`.
2. **Tools replace links.** Some tools replace the symlink with a new regular file when they save. chezmoi would then stop and ask before it overwrites the file. [06-overrides](../reference/chezmoi-scripts.md#06-overrides) runs before every apply. It removes the file if it equals the repo file; otherwise it keeps a `.bak-<time>` copy. Then it makes the link again, so the apply has nothing to ask.
3. **Deleted files leave dead links.** chezmoi does not remove a target whose source is gone. In copy mode, the old copy stays and works. In symlink mode, the link points to nothing. [50-stale-links](../reference/chezmoi-scripts.md#50-stale-links) removes those links after every apply. It runs last, so a file that changed from plain to template gets its new copy first.

## Real directories

chezmoi links files, not directories. `~/.config/yazi` is a real directory with links in it, so `ya pkg install` can put plugins next to the links. The same applies to `~/.config/tmux/plugins`.
