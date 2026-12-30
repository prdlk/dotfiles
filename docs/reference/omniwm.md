# OmniWM

OmniWM is the macOS window manager: the Umbriel desktop's workspaces, scratchpads, rules and keys (envfiles `umbriel/binds.toml`, `rules.toml`, `config.toml`, `studio-workspaces.toml.in`), on a Mac.

| | |
| --- | --- |
| Source | `dot_config/omniwm/`: `settings.luau` (settings, workspaces), `init.luau` (keys, rules, event handlers), `shell/shell.luau` (the bar), `shell/themes/hazy-peak.luau` (its palette), `shell/lib/mullion/workspaces.luau` (workspace symbols) |
| Target | `~/.config/omniwm/`, macOS only (`.chezmoiignore.tmpl` ignores it elsewhere) |
| Install | macOS: the `omniwm` cask in `.chezmoidata/packages.yaml` (macOS 26, Apple silicon), with the `raycast` (launcher) and `brave-origin` (browser) casks its keys open. Arch and Ubuntu: not installed |

Every file is a symlink into the repo (symlink mode); changes made in OmniWM's Settings window write through to `settings.luau`, and Edit Bar and Settings > Styles & Widgets changes to `shell/shell.luau`. OmniWM's own files in `~/.config/omniwm` (`omniwm-config.d.luau`, `shell/default/`, `shell/mullion/`, `shell/omniwm.d.luau`, `shell/themes/wallpaper.luau`, `.backups/`, `flex/`) are not managed.

The config uses only keys and functions in `omniwm-config.d.luau` of OmniWM v0.9.7.

## Modifiers

On Linux keyd makes the Corne's Left Alt thumb Super. macOS has no keyd, so that thumb sends Left Option, and OmniWM matches modifier sides exactly:

| Umbriel | macOS chord prefix | `init.luau` constant |
| --- | --- | --- |
| `Mod` / `Super` | `Left Option` | `MOD` |
| `Alt` | `Right Option` | `ALT` |
| `Mod+Alt` | `Left Option+Right Option` | `MOD_ALT` |
| `Super+Alt+Ctrl` | `Control+Option+Command` | `CAG` |
| `Ctrl`, `Shift` | `Control`, `Shift` | |

`hotkeys = {}` in `settings.luau` leaves every built-in shortcut unassigned; every binding is a `wm.keymap.set` call in `init.luau`.

## Workspaces

| Workspace | Display | Layout |
| --- | --- | --- |
| `1` | main | Dwindle |
| `2` | main | Niri; browsers left at 40%, terminals right at 60% |
| `3` | main | Niri; new columns 50% wide, focused column centered |
| `4` | main | Dwindle |
| `5`–`7` | main | default (Niri) |
| `8`–`9` | second | default (Niri) |

`Mod+1`–`9` and `Alt+Q W E R Y U I O` pick slot N on the display in use (the last one when N is past it); with `Shift` they move the window and follow, `Mod+Alt+Shift+1`–`9` move it and stay.

## Scratchpads

| Slot | App | Key |
| --- | --- | --- |
| 1 | Google Home | `Mod+Ctrl+H` |
| 2 | Fastmail | `Ctrl+Opt+Cmd+E` |
| 3 | Beeper | `Ctrl+Opt+Cmd+M` |
| 4 | Todoist | `Ctrl+Opt+Cmd+T` |
| 5 | Claude | `Ctrl+Opt+Cmd+'`, `Ctrl+Opt+Cmd+A`, `Mod+Ctrl+A` |
| 6 | Murmur | `Ctrl+Opt+Cmd+H` |
| 7 | Gemini | `Ctrl+Opt+Cmd+G` |
| 8 | Notion Calendar | `Ctrl+Opt+Cmd+C` |
| 9 | tldraw | `Mod+Ctrl+T` |

A key shows or hides its slot and starts the app when the slot is empty. `Mod+Q` on a scratchpad hides it; `Mod+Shift+Q` closes it. `Mod+Grave` is the Quake terminal (Ghostty, top, 56.25% × 50%).

Google Home, Murmur, Gemini, Excalidraw, YouTube, Hermes and Orca are matched by app name; confirm each with `osascript -e 'id of app "<Name>"'` and switch its entry to a bundle ID when one exists.

## Launcher

Raycast takes Vicinae's place. OmniWM's own Command Palette, window switcher and clipboard history are unbound or off (`settings.luau`).

| Key | Raycast |
| --- | --- |
| `Mod+Space`, `Mod+Alt+Space` | Root search (`open -a Raycast`) |
| `Mod+Shift+Space`, `Mod+Ctrl+E` | `raycast://extensions/raycast/emoji-symbols/search-emoji-symbols` |
| `Mod+P`, `Mod+Ctrl+V` | `raycast://extensions/raycast/clipboard-history/clipboard-history` |
| `Alt+Tab`, `Ctrl+Opt+Cmd+Delete` | `raycast://extensions/raycast/navigation/switch-windows` |
| `Ctrl+Opt+Cmd+P` | `raycast://extensions/raycast/snippets/search-snippets` |

A deeplink that does nothing: copy the command's own with ⌘K › Copy Deeplink in Raycast and replace it in `init.luau`. Raycast's own hotkey (⌥Space by default) does not tell Left from Right Option; set it to another key or none in Raycast's settings so `Mod+Space` stays OmniWM's.

The browser is Brave Origin (`com.brave.Browser.origin`): workspace 2's rule, `Ctrl+Opt+Cmd+K`, `Mod+Shift+B` and `Mod+Alt+Shift+B` (incognito).

## Bar

The bar is [Mullion](https://github.com/olujicz/omniwm-mullion) (`profile = "mullion"`), a community style of Liquid Glass capsules. It is installed from OmniWM's **Community** window into `shell/mullion/`, which also records its helper's approval under `shellPermissions` in `settings.luau`; a Mac without it falls back to the Default style. `profiles.mullion` in `shell/shell.luau`:

- A transparent, full-height strip on the left edge (`position = "left"`, `fullWidth = true`, `transparentBackground = true`), so only the glass capsules show. Its space is reserved; windows tile beside it.
- Every tile in the `center` lane, so they stack around the middle of the left edge, 48 pt wide (`height = 48`, Mullion's own size; tiles scale with it). Top to bottom: microphone and Live Activity (only while something is live: media, a meeting, an alert), the workspaces capsule, scratchpads, notifications, the System & Connectivity capsule (Wi-Fi, Bluetooth, input source, batteries, volume), the clock. Mullion's power, Control Center, menu bar tray and OmniWM tiles are left out as duplicates. `helper` and `system-stats` draw nothing at rest.
- Only workspaces with windows show (`hideEmptyWorkspaces = true`), each with an SF Symbol instead of its number (`shell/lib/mullion/workspaces.luau`, which overrides the style's file): `1` sparkles (agents), `2` terminal (browsers and terminals), `3` split columns, `4` scribble (Excalidraw), `8` and `9` displays.
- `theme = "hazy-peak"`, `windowLevel = "status"` (Mullion's tooltips open behind its panels at `popup`).

`profiles.default` keeps the Default style across the top in Hazy Peak, for a Mac without Mullion.

macOS's own menu bar stays on automatic hiding (System Settings > Control Center > Automatically hide and show the menu bar: Always); with the bar off the top edge, pushing the pointer against it still slides the system menu bar in.

`omniwmctl query shell-widgets` lists the loaded widgets and any configuration problems.

## Not ported

No OmniWM counterpart: the `tailremote` named workspace, picture-in-picture pinning, opacity and blur rules, the master layout. Left to macOS or the app: media, volume and brightness keys, dictation, the Omarchy shell keys.

## Permissions

OmniWM needs Accessibility, Input Monitoring and Screen Recording. Turn off the three-finger Mission Control and swipe-between-pages trackpad gestures: OmniWM uses three-finger swipes. Secure Input (password fields) pauses sided and Option-letter shortcuts.
