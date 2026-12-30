-- OmniShell bar: the Mullion community style (installed by OmniWM's Community
-- window into shell/mullion/, not managed here), its Liquid Glass capsules
-- stacked at the bottom of a transparent strip on the left edge. `default`
-- below is the fallback Default style in Hazy Peak (themes/hazy-peak.luau).
-- OmniWM writes Edit Bar and Settings > Bar changes back here, through the
-- symlink into the chezmoi source.
return {
    profile = "mullion",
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
            -- Live Activity (only while something is live), workspaces and
            -- scratchpads, notifications, the System & Connectivity capsule
            -- (Wi-Fi, Bluetooth, batteries, volume), the clock. Dropped as
            -- duplicates: power (the Apple menu), Control Center (controls),
            -- the menu bar tray, the OmniWM menu.
            leading = {},
            trailing = {},
            center = {
                "mic",
                "live",
                "helper",
                "system-stats",
                "workspaces",
                "scratchpads",
                "notifications",
                "controls",
                "clock",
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
                -- Mullion's own width; tiles and symbols scale with it.
                height = 48,
                backgroundOpacity = 0.25,
                showAccentHighlights = true,
            },
        },
    },
}
