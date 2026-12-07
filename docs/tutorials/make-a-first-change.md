# Make a first change

In this tutorial, we make two small changes: we add an alias, and we change a tmux setting. On the way, we see the two kinds of files in this setup: symlinks and rendered copies. At the end, we undo both changes.

You need a machine that you set up with [Set up a new machine](set-up-a-machine.md).

## 1. Go to the repo

```sh
cd ~/.local/share/chezmoi
git status --short
```

This is the chezmoi source directory. Every config comes from here.

## 2. Look at a symlink

```sh
ls -l ~/.config/tmux/tmux.conf
```

The output ends with `-> /home/<you>/.local/share/chezmoi/dot_config/tmux/tmux.conf`. The file in your home directory is a link into the repo.

## 3. Change a plain file

1. Open `~/.config/tmux/tmux.conf` in Neovim: `e.t`.
2. Find the line `set -g history-limit 50000`.
3. Change `50000` to `60000` and save.
4. Run `git status --short` in the repo.

The output shows ` M dot_config/tmux/tmux.conf`. You edited the live config, and the repo has the change at once. No `chezmoi` command was necessary.

## 4. Look at a rendered copy

```sh
ls -l ~/.config/shell/aliases.sh
```

This file is not a link. A template, `dot_config/shell/aliases.sh.tmpl`, makes it from `.chezmoidata/aliases.yaml`. An edit to this file is lost at the next apply.

## 5. Add an alias

1. Open `.chezmoidata/aliases.yaml`.
2. In the `Tools` section, add this line below the `gg` item:

   ```yaml
   - { name: "hi", cmd: "echo hello" }
   ```

3. Save the file.
4. Show the change before you apply it:

   ```sh
   chezmoi diff
   ```

   The diff shows `alias hi='echo hello'` in `aliases.sh` and a `function hi` in `20-aliases.fish`.

5. Apply:

   ```sh
   chezmoi apply
   ```

6. Start a new fish: `exec fish`.
7. Type `hi`. The shell prints `hello`.

One line of YAML gave the alias to fish, bash and zsh.

## 6. Undo the changes

1. In `.chezmoidata/aliases.yaml`, remove the `hi` line.
2. In `~/.config/tmux/tmux.conf`, change `60000` back to `50000`.
3. Run `chezmoi apply`.
4. Run `chezmoi diff`. The output is empty.

We do not use `git checkout` here, because it would also remove changes that you did not commit.

## What we did

We changed a symlinked file in place, and we changed template data and applied it. For real changes, you commit and push from the repo, then run `update` on the other machines.

Next steps:

- [How to change a config](../how-to/change-a-config.md) covers templates, private files and new files.
- [About symlink mode](../explanation/symlink-mode.md) tells why some files are links and others are copies.
