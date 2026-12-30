--!strict
-- OmniWM settings: the Umbriel session's look and layout (envfiles umbriel/config.toml,
-- studio-workspaces.toml.in) on macOS. Keys, rules and events: init.luau.
local settings: OmniWMSettings = {
    general = {
        defaultLayoutType = "niri",
        ipcEnabled = true, -- omniwmctl
        animationSpeed = 2.0, -- Umbriel's ~100 ms springs
        slideWorkspaceSwitches = false,
        workspaceSwitchWrapAround = false,
    },
    focus = {
        followsMouse = false,
        moveMouseToFocusedWindow = true, -- input.cursor.follows_focus
        followsWindowToMonitor = false, -- init.luau follows per key
        crossesMonitorAtEdge = true,
        moveCrossesMonitorAtEdge = true,
    },
    gaps = { size = 8, outer = { left = 8, right = 8, top = 8, bottom = 8 } },
    niri = {
        fitToVisibleContainerCount = false,
        centerFocusedColumn = "never",
        alwaysCenterSingleColumn = true, -- center_underfull_strip
        singleWindowFit = "container_primary_span", -- a lone column keeps its width
        containerPrimarySpanPresets = { 1 / 3, 1 / 2, 2 / 3 },
        defaultContainerPrimarySpan = 0.7,
        resizeStepPercent = 5,
        edgeGaps = false, -- the outer gaps are the edge gaps
    },
    dwindle = { resizeStepPercent = 5 },
    borders = { enabled = true, width = 3, color = { red = 1, green = 1, blue = 1, alpha = 1 } },
    overview = { zoom = 0.5 }, -- Umbriel 0.4; 0.5 is OmniWM's floor
    -- Raycast is the launcher, window switcher and clipboard history (init.luau).
    windowSwitcher = { enabled = false, commandTab = "disabled", optionTab = "disabled" },
    gestures = {
        scrollEnabled = true,
        fingerCount = 3,
        workspaceSwipeEnabled = true,
        workspaceSwipeFingerCount = 3,
        workspaceSwipeAxis = "vertical",
        workspaceSwipeEdgeBehavior = "none",
    },
    clipboard = { historyEnabled = false },
    commandPalette = {
        unifiedSearch = true,
        searchedModes = { "applications", "windows", "commands", "files" },
    },
    -- Umbriel's qconsole scratchpad: top, 56.25% wide, half the height.
    quakeTerminal = {
        enabled = true,
        provider = "ghostty",
        position = "top",
        widthPercent = 56.25,
        heightPercent = 50,
        monitorMode = "focusedWindow",
    },
    scratchpads = {
        autoHide = false,
        labels = {
            ["1"] = "home",
            ["2"] = "fastmail",
            ["3"] = "beeper",
            ["4"] = "todoist",
            ["5"] = "claude",
            ["6"] = "murmur",
            ["7"] = "gemini",
            ["8"] = "calendar",
            ["9"] = "tldraw",
        },
    },
    appearance = { tabRailPosition = "top", tabRailMode = "reserved" },
    -- Empty: every global default is unassigned; init.luau binds all keys.
    hotkeys = {},
    -- 1-7 on the main display, 8-9 on the second, so slot N is workspace N on main.
    workspaces = {
        { id = "B4A10758-1D29-4195-9CA7-623FD1B20B72", name = "1", layoutType = "niri", monitorAssignment = { type = "main" } },
        { id = "11DB58CC-B916-4F5A-AF0C-2368B3CCA120", name = "2", layoutType = "niri", monitorAssignment = { type = "main" } },
        { id = "CC02F2D8-3376-45A4-BA51-DA11207C8388", name = "3", layoutType = "niri", monitorAssignment = { type = "main" } },
        { id = "59356F00-AD07-43A4-8A79-9FD8FBBEFFAB", name = "4", layoutType = "dwindle", monitorAssignment = { type = "main" } },
        { id = "409378C3-247B-4782-9B5D-944023ACE0B9", name = "5", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "FB64CB1C-C8BF-4AC3-B795-6CFB95DDDF6B", name = "6", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "90738EE3-AF4B-485E-BFAB-3ADB831E3870", name = "7", layoutType = "default", monitorAssignment = { type = "main" } },
        { id = "D12EFBCB-1D0B-44E7-9621-AD01C659BB1E", name = "8", layoutType = "default", monitorAssignment = { type = "secondary" } },
        { id = "E2C76A13-FBBF-4042-BBA6-1D644701FD24", name = "9", layoutType = "default", monitorAssignment = { type = "secondary" } },
    },
    island = {
        enabled = false,
    },
    shellPermissions = {
        programs = {
            {
                command = {
                    "provider.zsh",
                },
                denied = false,
                name = "helper",
                payload = "181d3149f45ccfcc38aa6b02622c0fd3e4f6e7f0a6be9e385705a2a390df748b",
                sha256 = "96ad0c7a324e961bf85862e117aaa06a22da7f30564961b51621842425f442a3",
                source = "origin:1486348142/style/styles/mullion",
                version = "0.13.1",
            },
        },
    },
}
return settings
