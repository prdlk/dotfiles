# OmniWM

OmniWM is the macOS window manager: the Umbriel desktop's workspaces, scratchpads, rules and keys (envfiles `umbriel/binds.toml`, `rules.toml`, `config.toml`, `studio-workspaces.toml.in`), on a Mac.

| | |
| --- | --- |
| Source | `dot_config/omniwm/`: `settings.luau` (settings, workspaces), `init.luau` (keys, rules, event handlers), `shell/shell.luau` (the bar), `shell/themes/hazy-peak.luau` (its palette), `shell/lib/mullion/workspaces.luau` (workspace symbols), `shell/lib/mullion/glass.luau` (Mullion's glass, one tint changed), `shell/widgets/timer/` (the timer widget), `shell/widgets/weather/init.luau` (OmniWM's weather tile as a circle), `shell/widgets/clock/` (the clock tile), `shell/widgets/spacer/init.luau` (space between groups) |
| Target | `~/.config/omniwm/`, macOS only (`.chezmoiignore.tmpl` ignores it elsewhere) |
| Install | macOS: the `omniwm` cask in `.chezmoidata/packages.yaml` (macOS 26, Apple silicon), with the `raycast` (launcher) and `brave-origin` (browser) casks its keys open, and the `terminal-notifier` formula the Mullion bar uses. Arch and Ubuntu: not installed |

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
| `2` | main | Dwindle (switched in OmniWM's Settings; the browsers-left, terminals-right column order applies only while it is Niri) |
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

- A transparent, full-height strip on the left edge (`position = "left"`, `fullWidth = true`, `transparentBackground = true`), so only the glass capsules show, 2 pt in from the screen's edge (`xOffset = 2`). Its space is reserved (the bar's 48 pt; offsets don't change it, and the 8 pt outer gap covers the 2); windows tile beside it.
- Every tile in the `center` lane, so they stack around the middle of the left edge, 48 pt wide (`height = 48`, Mullion's own size: on the 27-inch Studio Display its 42 pt circles match the Dock's; tiles, symbols and the clock's type scale with it). OmniShell spaces a lane's tiles a fixed 8 pt apart; a `spacer` (`shell/widgets/spacer/`, an invisible 1 pt slot, which takes the 8 pt gap on each side) between groups sets them 17 pt apart. Top to bottom, the groups:
  - `weather`: OmniWM's own weather, the condition symbol over the temperature in one circular tile (`shell/widgets/weather/init.luau` overrides the default widget's tile; Mullion's would be an oval); click for the forecast. Its location is the top-level `weather = { city = "Ashburn, VA", units = "fahrenheit", refresh = 15 }` (Open-Meteo, every 15 minutes; OmniWM has no auto-location).
  - `mic` and `live`: only while something is live (microphone in use, Now Playing, a meeting countdown ring from 10 minutes out, CPU, heat, disk or memory alerts). A minute before a call the meeting card opens by itself (`meetingCard = true`); when OmniWM can't show it, a macOS notification comes instead, and with `terminal-notifier` clicking it joins the call.
  - `workspaces`, `columns` (the active workspace's Niri column map, from two columns; click a column to focus it), `scratchpads`.
  - `timer`: this repo's countdown widget (`shell/widgets/timer/`), a radial ring; see [Timer](#timer).
  - `controls`: Wi-Fi, batteries (headphones, mouse, trackpad) and volume shown; Bluetooth behind its More chevron; the keyboard-layout tile hidden.
  - `notifications`.
  - `clock`, last: `shell/widgets/clock/` in place of Mullion's tile, on one type scale: the hour, minutes and day in one size and weight, the meridiem and weekday in one small size and the secondary colour (Mullion's set the hour bold, the minutes light and the day larger than the weekday). Its panel is Mullion's: the month, the next meeting's card with **Join**, 8 upcoming events and 3 due reminders.
  - `helper` and `system-stats` draw nothing at rest (the helper reads the macOS menu bar; system-stats anchors the alerts' panel).

  Mullion's power, Control Center, menu bar tray and OmniWM tiles are left out as duplicates.
- Only workspaces with windows show (`hideEmptyWorkspaces = true`), each with an SF Symbol instead of its number (`shell/lib/mullion/workspaces.luau`, which overrides the style's file): `1` sparkles (agents), `2` terminal (browsers and terminals), `3` split columns, `4` scribble (Excalidraw), `8` and `9` displays.
- `theme = "hazy-peak"`, `windowLevel = "status"` (Mullion's tooltips open behind its panels at `popup`).
- One tint for every capsule: `shell/lib/mullion/glass.luau` is a copy of Mullion 0.13.1's, which the shell folder's `lib/` puts in its place, with `TINT` and `COLUMN_TINT` set to a 90% grey (`#59595BE6`). Mullion's ~72% tint looks grey over the wallpaper's fog and clear over its dark forest, so tiles a few points apart differed. After a Mullion update, copy its file again and re-apply those two lines.
- Greyscale app icons, to match the Hazy Peak palette. `workspaceBar.iconOverrides` in `settings.luau` (one of the bar settings that stay global) points each app's bundle ID at `~/.config/omniwm/icons/<bundle id>.png`, which [`omniwm-mono-icons`](scripts.md#omniwm-mono-icons) renders in greyscale from the installed app ([47-omniwm-icons](chezmoi-scripts.md#47-omniwm-icons) runs it on apply). OmniWM has no greyscale effect of its own: an icon's `color` paints over its whole shape. The list holds the apps the rules and keys open plus the ones in `/Applications`; an app not listed, or not installed, keeps its colour icon. To add one: add its line, run `omniwm-mono-icons`, then save `settings.luau`. OmniWM keeps an image it couldn't load (or an old one) until the entry's path changes, and the bar caches icons until its style reloads, so a redrawn icon shows after an OmniWM restart or a style switch (`omniwmctl shell profile default`, then `mullion`).
- Every one-symbol tile is a circle: Mullion's side-bar button draws one child in a circle and several as an oval, so the weather tile packs its symbol and temperature into one column and the timer draws one ring; the clock passes each line as its own child, which keeps it a pill.

Mullion's extras (its README's optional dependencies; Control Center > **Extras** shows which are ready):

| Extra | Here |
| --- | --- |
| Mullion helper (`provider.zsh`, part of the style) | Approved: its `shellPermissions` entry in `settings.luau`. Reads what the macOS menu bar shows, and meetings' call links from Calendar through OmniWM's Full Disk Access |
| `terminal-notifier` | Installed: a meeting notification's click joins the call |
| `mullion-helper` (Homebrew, `olujicz/tap`) | Not installed: it reads iPhone, iPad and Watch batteries (the phone is Android) and call links without Full Disk Access |
| Recipes **Mullion Players**, **Mullion AirPods** | Installed and on from Community (`~/.config/omniwm/flex/`, not managed). AirPods noise control also needs `pods-control`; not installed, as the headphones aren't AirPods |
| OpenLogi (Logitech batteries), Dimmerly (monitor brightness) | Not installed: OpenLogi replaces Logi Options+, and the Studio Display dims natively |

Keys for the bar's actions (`init.luau`, through `shell trigger` / `shell toggle`):

| Key | Action |
| --- | --- |
| `Mod+M` | Now Playing panel |
| `Mod+Shift+M` | Mute or unmute the microphone |
| `Mod+Ctrl+M` | Join the current meeting (needs **Settings > Network & Permissions > Opening Links** allowed for Mullion) |
| `Mod+I` | System Stats panel |

`profiles.default` keeps the Default style across the top in Hazy Peak, for a Mac without Mullion.

macOS's own menu bar stays visible (automatic hiding off) and keeps the clock, notifications and Wi-Fi. Through the Mullion helper, the notifications tile and the Wi-Fi tile step aside (Wi-Fi behind the controls' More chevron) while the menu bar shows their items, so nothing shows twice; the clock tile stays, as macOS can't hide its own clock.

`omniwmctl query shell-widgets` lists the loaded widgets and any configuration problems.

### Timer

`shell/widgets/timer/` is a countdown widget written for this bar, drawn with the active style's look (Mullion's glass circle and panel). It is a radial ring: the arc is the time left, draining clockwise from twelve o'clock and easing from one second to the next (OmniShell animates an open arc's sweep). Inside the ring: a timer symbol at rest, the minutes left (seconds in the last minute, hours past one), a pause symbol (and a grey arc) while paused, a red bell in a full red ring at zero. Adding time lengthens the ring's span, so the arc grows rather than overflowing. Click it for the panel: the same ring, 150 pt, around the `m:ss` left and the label, then one button per preset, **Pause**/**Resume**, **+N m** and **Reset** (**Dismiss** once done). Right-click adds the step, or starts it at rest.

| Option (`profiles.mullion.widgets.timer`, or Settings > Styles & Widgets > Bar) | Default |
| --- | --- |
| `presets`: minutes, comma-separated, up to six | `"5, 15, 25, 50"` |
| `label`: the name in the panel and tooltip | `"Timer"` |
| `step`: minutes the **+** button and right-click add | `5` |

There is one timer for every display. Its state (a Unix deadline, or the time left while paused) is in the widget's durable store, so it survives reloads and restarts. The tile reads the clock only while running or done, so an idle or paused timer never redraws. OmniShell widgets have no sound or notification API, so the finished timer only turns the tile red. `omniwmctl shell trigger timer start <minutes>`, `pause`, `resume` and `reset` drive it from scripts or keys.

## Motion

OmniWM's springs are niri's own (critically damped; stiffness 800 for moves and resizes, 1000 for workspace swipes) scaled by `general.animationSpeed` squared. `animationSpeed = 2.5` makes them 5000: 95% of a move in about 67 ms, a little under Umbriel's 95 ms snap spring, which leaves room for the Accessibility API placing each frame. Dwindle's 200 ms curve becomes 80 ms. As in Umbriel, the focus border flips without a fade (`focusBorderFadeIn = false`) and workspace switches don't slide.

## Not ported

No OmniWM counterpart: the `tailremote` named workspace, picture-in-picture pinning, opacity and blur rules, the master layout. Left to macOS or the app: media, volume and brightness keys, dictation, the Omarchy shell keys.

## Permissions

OmniWM needs Accessibility, Input Monitoring and Screen Recording. Turn off the three-finger Mission Control and swipe-between-pages trackpad gestures: OmniWM uses three-finger swipes. Secure Input (password fields) pauses sided and Option-letter shortcuts.
