# How to customize tmux

`dot_config/tmux` and `dot_config/tmux-palette` are symlinks. Edit them in place. The facts are in [tmux](../reference/tmux.md).

## Reload the config

Press `prefix q`. For a change to `default-terminal` features, run `tmux kill-server`.

## Add a palette item

1. Open `~/.config/tmux-palette/commands.json`.
2. Add an object to the list:

   ```json
   {
     "icon": "",
     "title": "htop",
     "description": "process viewer in a full-width popup",
     "category": "Tools",
     "aliases": ["procs"],
     "action": { "shell": "~/.config/tmux/popup-full.sh -E htop" }
   }
   ```

3. Select the action type:

   | Action | Use |
   | --- | --- |
   | `{ "tmux": "<command>" }` | A tmux command, for example `new-window -c '#{pane_current_path}' 'exec lazygit'` |
   | `{ "shell": "<command>" }` | A shell command; the palette does not open again when it ends |
   | `{ "palette": "<name>" }` | Open `palettes/<name>.json` |

4. Use `exec` before a program in a new window, so the tab shows the program icon.
5. Add the program to `packages.yaml` if it is new. See [Add a package](add-a-package.md).
6. Press `ctrl+space` and type the title to test the item.

## Add a key binding

1. Open `~/.config/tmux/tmux.conf`.
2. Add a binding with a note, so `prefix ?` lists it:

   ```sh
   bind -N "Htop in a popup" H run-shell -b "~/.config/tmux/popup-full.sh -E htop"
   ```

3. Use `popup-full.sh` for popups, so the popup is full width and dims the window behind it.
4. If Ghostty must send the key, add the chord to both `~/.config/ghostty/keybinds-linux` (`ctrl+shift+KEY`) and `keybinds-macos` (`super+KEY`). See [Ghostty](../reference/ghostty.md#keybindings).
5. Press `prefix q`.

## Add a tab icon

1. Open `~/.config/tmux/tmux-nerd-font-window-name.yml`.
2. Add the program name and a literal Nerd Font glyph under `icons:`. The plugin does not read `\U` escapes.
3. Press `prefix q`.

## Change a tab color

Edit the `@tab-*` options in `tmux.conf`. On Omarchy, the active theme sets these options; change the theme template in `~/.config/omarchy/themed/tmux-colors.conf.tpl` instead.
