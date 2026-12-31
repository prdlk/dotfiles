-- OmniShell bar: the Mullion community style (installed by OmniWM's Community
-- window into shell/mullion/, not managed here), its Liquid Glass capsules
-- stacked mid-height on a transparent strip on the left edge. `default`
-- below is the fallback Default style in Hazy Peak (themes/hazy-peak.luau).
-- OmniWM writes Edit Bar and Settings > Bar changes back here, through the
-- symlink into the chezmoi source.
return {
    profile = "mullion",
    -- The weather widget's location (Open-Meteo, no auto-location), every 15 min.
    weather = { city = "Ashburn, VA", units = "fahrenheit", refresh = 15 },
    profiles = {
        default = {
            theme = "hazy-peak",
            -- Apple logo (privacy indicators, system menu), the focused app's
            -- menus, workspaces with their app icons, open scratchpads.
            leading = { "apple-menu", "app-menu", "workspaces", "scratchpads" },
            center = { "active-window" },
            trailing = {
                "media",
                "notifications",
                "volume",
                "wifi",
                "battery-details",
                "control-center",
                "clock",
            },
            workspaceBar = {
                position = "overlappingMenuBar",
                fullWidth = true,
                -- Above the menu bar's own level: macOS still slides its
                -- auto-hidden menu bar in when the pointer touches the top
                -- edge, and at "popup" this bar stays drawn (and clicked) over it.
                windowLevel = "floating",
                height = 30,
                -- A graphite plate at Ghostty's glass opacity: light text on
                -- the fog-grey wallpaper itself is unreadable.
                barFill = "background/0.85",
                showItemBackgrounds = false,
                showAccentHighlights = true,
                showLabels = true,
                -- System stats stay on the Toggle System Stats key.
                systemStatsButton = false,
                reserveLayoutSpace = true,
            },
        },
        mullion = {
            theme = "hazy-peak",
            -- Every tile in the center lane, so on a full-height left bar they
            -- stack around the middle of the edge; the strip itself is
            -- transparent, so only the glass capsules show. Top to bottom:
            -- weather; what's live (mic in use, Now Playing, a meeting
            -- countdown, CPU / heat / disk alerts; nothing at rest); the work:
            -- workspaces, the active workspace's Niri column map, scratchpads;
            -- the timer (widgets/timer); devices, sound and network,
            -- notifications; the clock with its agenda, last.
            -- Dropped as duplicates or noise on a desk Mac: power (the Apple
            -- menu), Control Center (controls), the menu bar tray, the OmniWM
            -- menu, the keyboard-layout tile (one layout).
            leading = {},
            trailing = {},
            -- Groups sit 17 pt apart (a widgets/spacer between them), the tiles
            -- within a group OmniShell's fixed 8 pt.
            center = {
                -- OmniWM's weather on Mullion's glass; click for the forecast.
                "weather",
                "spacer",
                "mic",
                "live",
                -- Draws nothing at rest; must follow live (Mullion's options).
                "helper",
                "workspaces",
                "columns",
                "scratchpads",
                "spacer",
                "timer",
                "spacer",
                "controls",
                "notifications",
                "spacer",
                -- Hours over minutes and the date; click for the month, the
                -- next meeting's card (Join) and the agenda.
                "clock",
                -- Hidden 1 pt anchor for the System Stats panel the alerts
                -- open; last in the lane so its lane gap sits at the end.
                "system-stats",
            },
            widgets = {
                -- The clock's panel: 8 upcoming events and 3 due reminders.
                clock = { date = true, agendaEvents = 8, reminders = 3 },
                -- Meeting countdown ring from 10 minutes out; a minute before a
                -- call the meeting card opens by itself with Join (call links
                -- from Calendar through OmniWM's Full Disk Access).
                live = { meetingMinutes = 10, meetingCard = true },
                -- The countdown timer's presets (minutes), label and step.
                timer = { presets = "5, 15, 25, 50", label = "Timer", step = 5 },
                -- The column map from two columns, one row of four.
                columns = { minColumns = 2, perRow = 4 },
                -- Batteries shown: the headphones, MX Master and trackpad.
                controls = { wifi = "show", bluetooth = "more", layout = "hide", batteries = "show", volume = "show" },
            },
            workspaceBar = {
                position = "left",
                fullWidth = true,
                transparentBackground = true,
                showItemBackgrounds = true,
                -- Only workspaces with windows; lib/mullion/workspaces.luau
                -- gives each a symbol instead of its number.
                hideEmptyWorkspaces = true,
                windowLevel = "status",
                -- Mullion's own size, made for a side bar: on the 27-inch Studio
                -- Display (2560 x 1440 pt) its 42 pt circles match the Dock's.
                -- Tiles, symbols and the clock's type scale with it.
                height = 48,
                -- 2 pt in from the screen's left edge.
                xOffset = 2,
                backgroundOpacity = 0.25,
                showAccentHighlights = true,
            },
        },
    },
}
