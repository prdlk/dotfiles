-- OmniWM keys, rules and events: envfiles umbriel/binds.toml and rules.toml and the
-- umbriel-* helpers, on macOS. Settings: settings.luau.
local wm = omniwm

-- The Corne's keys as macOS sees them (no keyd here): the Left Alt thumb is Umbriel's Mod.
local MOD = "Left Option"
local ALT = "Right Option"
local MOD_ALT = "Left Option+Right Option"
local CAG = "Control+Option+Command"

local GHOSTTY = "com.mitchellh.ghostty"
local BRAVE = "com.brave.Browser.origin" -- Brave Origin
local BROWSERS = { BRAVE, "com.google.Chrome", "org.chromium.Chromium", "org.mozilla.firefox", "com.apple.Safari" }
local TERMINALS = { GHOSTTY, "net.kovidgoyal.kitty", "org.alacritty", "com.github.wez.wezterm" }

-- Scratch apps: slot (settings.luau labels), how its windows are matched, how it starts.
local SCRATCH = {
    { slot = 1, name = "Google Home" },
    { slot = 2, bundle = "com.fastmail.mac.Fastmail" },
    { slot = 3, bundle = "com.automattic.beeper.desktop" },
    { slot = 4, bundle = "com.todoist.mac.Todoist" },
    { slot = 5, bundle = "com.anthropic.claudefordesktop" },
    { slot = 6, name = "Murmur" },
    { slot = 7, name = "Gemini" },
    { slot = 8, bundle = "com.cron.electron" },
    { slot = 9, bundle = "com.tldraw.desktop" },
}

local function open(name: string) wm.launch({ "/usr/bin/open", "-a", name }) end
local function url(address: string) return wm.act.launch({ "/usr/bin/open", address }) end
local function sh(script: string) return wm.act.launch({ "/bin/sh", "-c", script }) end
-- Raycast is the launcher (Vicinae on Linux); its built-in commands by deeplink.
local RAYCAST = wm.act.launch({ "/usr/bin/open", "-a", "Raycast" })
local function raycast(command: string) return url("raycast://extensions/raycast/" .. command) end
local function complete(ctx, list: string) return not (ctx.truncated and ctx.truncated[list]) end

-- Rules: rules.toml placement.

for _, id in BROWSERS do
    wm.rule { bundleId = id, assignToWorkspace = "2", assignToWorkspaceForAllWindows = true, initialContainerPrimarySpan = 0.4 }
end
-- Ghostty: only its first window goes to 2 (umbriel-ghostty); the other terminals always.
for _, id in TERMINALS do
    wm.rule { bundleId = id, assignToWorkspace = "2", assignToWorkspaceForAllWindows = id ~= GHOSTTY, initialContainerPrimarySpan = 0.6 }
end
wm.rule { appNameSubstring = "Hermes", assignToWorkspace = "1", assignToWorkspaceForAllWindows = true }
wm.rule { appNameSubstring = "Orca", assignToWorkspace = "1", assignToWorkspaceForAllWindows = true }
wm.rule { appNameSubstring = "Excalidraw", assignToWorkspace = "4", assignToWorkspaceForAllWindows = true }
wm.rule { bundleId = "com.1password.1password", layout = "float" }
wm.rule { bundleId = "org.localsend.localsendApp", layout = "float" }
for _, app in SCRATCH do
    if app.bundle then
        wm.rule { bundleId = app.bundle, scratchpad = app.slot }
    else
        wm.rule { appNameSubstring = app.name, scratchpad = app.slot }
    end
end

-- Events: umbriel-column-order, workspace 3's layout, per-window state.

local function kindOf(bundle: string?): string?
    if bundle and table.find(BROWSERS, bundle) then return "browser" end
    if bundle and table.find(TERMINALS, bundle) then return "terminal" end
    return nil
end

-- Workspace 2: browser columns leftmost, terminal columns rightmost, each kind in arrival order.
wm.on("window.open", function(e)
    local rows = e.windows
    local kind = kindOf(e.bundleId)
    if not rows or not kind or not complete(e, "windows") then return end
    local mine: number? = nil
    local kinds: { [number]: string } = {}
    local sizes: { [number]: number } = {}
    local count = 0
    for _, row in rows do
        if row.workspace == "2" and row.column and not row.floating then
            if row.id == e.id then mine = row.column end
            kinds[row.column] = kinds[row.column] or kindOf(row.bundleId) or "other"
            sizes[row.column] = (sizes[row.column] or 0) + 1
            count = math.max(count, row.column)
        end
    end
    if not mine or sizes[mine] > 1 then return end
    if kind == "browser" then
        local target = 1
        for column = 1, count do
            if column ~= mine and kinds[column] == "browser" then target += 1 end
        end
        if target ~= mine then wm.dispatch("window", "move-column-to-index", e.id, target) end
    else
        for column = mine + 1, count do
            if kinds[column] ~= "terminal" then
                wm.dispatch("window", "move-column-to-last", e.id)
                return
            end
        end
    end
end, { reads = { "windows", "columns" }, filter = { workspace = "2" } })

-- Workspace 3: every new column 50% wide.
wm.on("window.open", function(e)
    for _, row in e.windows or {} do
        if row.id == e.id and row.column and not row.floating then
            wm.dispatch("window", "set-container-primary-span", e.id, "50%")
        end
    end
end, { reads = { "windows", "columns" }, filter = { workspace = "3" } })

-- Workspace 3 keeps the focused column centered; Mod+Ctrl+Shift+C does the same everywhere
-- until the next reload (umbriel-toggle-center). No settings write.
local centerAll = false
wm.on("window.active", function(e)
    local tiled = false
    for _, row in e.windows or {} do
        if row.id == e.id then tiled = row.column ~= nil and not row.floating end
    end
    if not tiled then return end
    for _, ws in e.workspaces or {} do
        if ws.focused and ws.layout == "niri" and (centerAll or ws.name == "3") then
            wm.dispatch(wm.cmd.alignColumn("center"))
            return
        end
    end
end, { reads = { "windows", "columns", "workspaces", "details" } })

-- focus-swap / focus-move: the previously active workspace.
local currentWs: string? = nil
local previousWs: string? = nil
wm.on("workspace.active", function(e)
    if e.name and e.name ~= currentWs then
        previousWs = currentWs
        currentWs = e.name
    end
end)

-- Per-window key state: Mod+F's width cycle, Mod+Shift+P's picture-in-picture.
local widths: { [string]: { stage: string, span: number } } = {}
local pips: { [string]: boolean } = {}
wm.on("window.close", function(e)
    widths[e.id] = nil
    pips[e.id] = nil
end)

-- Helpers for the keys.

local function focusedRow(ctx, list)
    for _, row in list or {} do
        if row.id == ctx.windowId then return row end
    end
    return nil
end

-- The Niri action (or nothing) on Niri workspaces, the Dwindle one (or nothing) on Dwindle.
local function byLayout(niri, dwindle)
    return function(ctx)
        local action = if ctx.layout == "dwindle" then dwindle else niri
        if action then wm.dispatch(action) end
    end
end

-- The focused window when it is tiled. Layout actions (sizes, columns, splits, fullscreen) act on
-- the layout's selection, which a floating window never is: OmniWM refuses them (staleWindowId).
local function tiledRow(ctx)
    local row = focusedRow(ctx, ctx.workspaceWindows)
    return if row and not row.floating then row else nil
end
local TILED_READS = { reads = { "workspaceWindows" } }
local TILED_HELD = { reads = { "workspaceWindows" }, repeatWhileHeld = true }

-- byLayout for a tiled window; a floating one is left alone.
local function tiled(niri, dwindle)
    local run = byLayout(niri, dwindle)
    return function(ctx)
        if tiledRow(ctx) then run(ctx) end
    end
end

-- Run a move, then follow the window (focus.followsWindowToMonitor is off). The column move
-- needs a tiled window on Niri; Dwindle or a floating window takes the window move.
local function followed(column, window)
    return function(ctx)
        local id = ctx.windowId
        if not id then return end
        local columned = ctx.layout ~= "dwindle" and tiledRow(ctx) ~= nil
        wm.dispatch(if columned or not window then column else window)
        wm.dispatch("window", "focus", id)
    end
end

-- umbriel-workspace: slot N on the display in use; past the last one, the last one.
local function slotOf(ctx, n: number): number
    local rows = ctx.workspaces
    if not rows or not complete(ctx, "workspaces") then return n end
    local monitor: string? = nil
    for _, row in rows do
        if row.current then monitor = row.monitor end
    end
    local count = 0
    for _, row in rows do
        if row.monitor == monitor then count += 1 end
    end
    return if count > 0 then math.min(n, count) else n
end
local SLOT_READS = { reads = { "workspaces", "details" } }
local function switchSlot(n: number)
    return function(ctx) wm.dispatch(wm.cmd.switchWorkspace("slot", slotOf(ctx, n))) end
end
local function moveSlot(n: number, follow: boolean)
    return function(ctx)
        local id = ctx.windowId
        if not id then return end
        wm.dispatch(wm.cmd.moveToWorkspace("slot", slotOf(ctx, n)))
        if follow then wm.dispatch("window", "focus", id) end
    end
end

-- umbriel-tab-focus: H/L step through a tabbed column first, then on to the next column.
local function tabFocus(dir: "left" | "right")
    return function(ctx)
        local row = focusedRow(ctx, ctx.workspaceWindows)
        if ctx.layout == "niri" and row and row.column and row.columnPosition and row.columnSize then
            local tabbed = false
            for _, ws in ctx.workspaces or {} do
                if ws.current and ws.columns and ws.columns[row.column] then
                    tabbed = ws.columns[row.column].mode == "tabbed"
                end
            end
            if tabbed and dir == "right" and row.columnPosition < row.columnSize then
                wm.dispatch(wm.cmd.focusWindow("down-or-top"))
                return
            elseif tabbed and dir == "left" and row.columnPosition > 1 then
                wm.dispatch(wm.cmd.focusWindow("up-or-bottom"))
                return
            end
        end
        wm.dispatch(wm.cmd.focus(dir))
    end
end

-- umbriel-launch: focus the app's most recent window, cycle while one has focus, else start it.
local function focusOrLaunch(matches: (any) -> boolean, start: () -> ())
    return function(ctx)
        local rows = ctx.windows
        if not rows or not complete(ctx, "windows") then return end
        local found = {}
        local active: number? = nil
        for _, row in rows do
            if not row.scratchpad and matches(row) then
                table.insert(found, row)
                if row.id == ctx.windowId then active = #found end
            end
        end
        if #found == 0 then
            start()
        elseif active then
            wm.dispatch("window", "focus", found[active % #found + 1].id)
        else
            local best = found[1]
            for _, row in found do
                if (row.focusRank or math.huge) < (best.focusRank or math.huge) then best = row end
            end
            wm.dispatch("window", "focus", best.id)
        end
    end
end
local function byBundle(bundles: { string })
    return function(row) return row.bundleId ~= nil and table.find(bundles, row.bundleId) ~= nil end
end
local function byName(name: string)
    return function(row) return row.app ~= nil and string.find(row.app, name, 1, true) ~= nil end
end
local WINDOW_READS = { reads = { "windows", "details" } }

-- umbriel-scratchpad (one-display form): show or hide the slot; start the app when it is empty.
local function scratch(app)
    return function(ctx)
        local rows = ctx.windows
        if rows and complete(ctx, "windows") then
            for _, row in rows do
                if row.scratchpadSlot == app.slot then
                    wm.dispatch(wm.cmd.scratchpad("toggle", app.slot))
                    return
                end
            end
            if app.bundle then wm.openApp(app.bundle) else open(app.name) end
            return
        end
        wm.dispatch(wm.cmd.scratchpad("toggle", app.slot))
    end
end

-- The display after the focused window's, wrapping.
local function nextMonitor(ctx, step: number)
    local monitors, placement = ctx.monitors, ctx.placement
    if not monitors or not placement or #monitors < 2 then return nil end
    for index, monitor in monitors do
        if monitor.id == placement.display then return monitors[(index - 1 + step) % #monitors + 1] end
    end
    return nil
end
local function toMonitor(step: number)
    return function(ctx)
        local id, target = ctx.windowId, nextMonitor(ctx, step)
        if not id or not target then return end
        wm.dispatch("window", "move-to-workspace", id, { display = target.id })
        wm.dispatch("window", "focus", id)
    end
end
local MONITOR_READS = { reads = { "monitors", "placement" } }

local EMOJI = raycast("emoji-symbols/search-emoji-symbols")
local CLIPBOARD = raycast("clipboard-history/clipboard-history")
local SWITCH_WINDOWS = raycast("navigation/switch-windows")

-- omasnap: saved to ~/Pictures/Screenshots and copied.
local function shot(flags: string)
    return sh('d="$HOME/Pictures/Screenshots"; f="$d/$(date +%Y-%m-%d_%H-%M-%S).png"; mkdir -p "$d" && /usr/sbin/screencapture '
        .. flags .. ' "$f" && [ -f "$f" ] && /usr/bin/osascript -e "set the clipboard to (read (POSIX file \\"$f\\") as «class PNGf»)"')
end

-- umbriel-ghostty: a new Ghostty window where focus is; with none open, on workspace 2 (the rule).
local function newGhostty(ctx)
    for _, row in ctx.windows or {} do
        if row.bundleId == GHOSTTY then
            wm.launch({ "/usr/bin/osascript", "-e", 'tell application "Ghostty" to new window' })
            return
        end
    end
    wm.dispatch(wm.cmd.switchWorkspace(2))
    wm.openApp(GHOSTTY)
end

local function focusSwap(ctx)
    if ctx.monitors and #ctx.monitors > 1 then
        wm.dispatch(wm.cmd.focusMonitor("next"))
    else
        wm.dispatch(wm.cmd.switchWorkspace("back-and-forth"))
    end
end

local function focusMove(ctx)
    local id = ctx.windowId
    if not id then return end
    local target = nextMonitor(ctx, 1)
    if target then
        wm.dispatch("window", "move-to-workspace", id, { display = target.id })
    elseif previousWs then
        wm.dispatch("window", "move-to-workspace", id, previousWs)
    else
        return
    end
    wm.dispatch("window", "focus", id)
end

local function workspaceTo(dir: "left" | "right" | "up" | "down")
    return function(ctx)
        if ctx.workspace then
            wm.dispatch("workspace", "move-to-monitor", ctx.workspace, dir, { force = true })
        end
    end
end

-- hypr-swap-monitor-workspaces: with the display after the current one.
local function swapMonitors(ctx)
    local monitors = ctx.monitors
    if not monitors or #monitors < 2 then return end
    for index, monitor in monitors do
        local other = monitors[index % #monitors + 1]
        if monitor.current and monitor.frame and other.frame then
            local dir = if other.frame.x < monitor.frame.x then "left"
                elseif other.frame.x > monitor.frame.x then "right"
                elseif other.frame.y > monitor.frame.y then "up"
                else "down"
            wm.dispatch(wm.cmd.swapWorkspaceWithMonitor(dir))
            return
        end
    end
end

local FRAME_READS = { reads = { "workspaceWindows", "monitors", "frames" } }

-- The y axis grows upward: K (up) is +50.
local function nudge(dx: number, dy: number)
    return function(ctx)
        local row = focusedRow(ctx, ctx.workspaceWindows)
        if row and row.floating and row.frame then
            wm.dispatch("window", "set-floating-frame", row.id, { x = row.frame.x + dx, y = row.frame.y + dy })
        end
    end
end
local NUDGE_OPTS = { reads = { "workspaceWindows", "frames" }, repeatWhileHeld = true }

-- umbriel-maximize-cycle: fill the free space in view, then full width, then the old width.
local function widthCycle(ctx)
    local id = ctx.windowId
    local row = focusedRow(ctx, ctx.workspaceWindows)
    if not id or not row or row.floating then return end
    if ctx.layout ~= "niri" then
        wm.dispatch(wm.cmd.toggleFullscreen())
        return
    end
    local state = widths[id]
    if state and state.stage == "full" then
        wm.dispatch(wm.cmd.toggleContainerFullPrimarySpan())
        wm.dispatch(wm.cmd.setContainerPrimarySpan(string.format("%.2f%%", state.span * 100)))
        widths[id] = nil
    elseif state then
        wm.dispatch(wm.cmd.toggleContainerFullPrimarySpan())
        widths[id] = { stage = "full", span = state.span }
    elseif row.columnSpan then
        wm.dispatch(wm.cmd.expandContainerToAvailablePrimarySpan())
        widths[id] = { stage = "filled", span = row.columnSpan }
    else
        wm.dispatch(wm.cmd.toggleContainerFullPrimarySpan())
    end
end

local function visibleFrameOf(ctx, row)
    for _, monitor in ctx.monitors or {} do
        if monitor.id == row.monitor then return monitor.visibleFrame end
    end
    return nil
end

-- umbriel-float-square: floating, a centered square 4 px short of the usable height top and
-- bottom; tiled, center the column.
local function squareOrCenter(ctx)
    local row = focusedRow(ctx, ctx.workspaceWindows)
    if not row then return end
    if not row.floating then
        if ctx.layout == "niri" then wm.dispatch(wm.cmd.alignColumn("center")) end
        return
    end
    local area = visibleFrameOf(ctx, row)
    if not area then return end
    local side = math.min(area.height - 8, area.width)
    wm.dispatch("window", "set-floating-frame", row.id, {
        x = area.x + (area.width - side) / 2, y = area.y + (area.height - side) / 2, width = side, height = side,
    })
end

-- umbriel-pip: float at 633x361, 8 px from the left and the bottom; again to tile.
-- OmniWM has no window pinned on every workspace, so this floats and places only.
local function pip(ctx)
    local row = focusedRow(ctx, ctx.workspaceWindows)
    if not row then return end
    if pips[row.id] and row.floating then
        wm.dispatch("window", "toggle-floating", row.id)
        pips[row.id] = nil
        return
    end
    local area = visibleFrameOf(ctx, row)
    if not area then return end
    if not row.floating then wm.dispatch("window", "toggle-floating", row.id) end
    wm.dispatch("window", "set-floating-frame", row.id, { x = area.x + 8, y = area.y + 8, width = 633, height = 361 })
    pips[row.id] = true
end

-- umbriel-close: Mod+Q hides a scratchpad instead of closing its window; Mod+Shift+Q
-- (quit = true) closes a scratchpad window and does nothing elsewhere.
local function close(quit: boolean)
    return function(ctx)
        local row = focusedRow(ctx, ctx.windows)
        local slot = row and row.scratchpadSlot
        if quit then
            if slot then wm.dispatch(wm.cmd.closeFocusedWindow()) end
        elseif slot then
            wm.dispatch(wm.cmd.scratchpad("toggle", slot))
        else
            wm.dispatch(wm.cmd.closeFocusedWindow())
        end
    end
end

local key = wm.keymap.set

-- Launcher and shell: Vicinae's keys open Raycast.
key(MOD .. "+Space", RAYCAST)
key(MOD_ALT .. "+Space", RAYCAST)
key(MOD .. "+Shift+Space", EMOJI)
key(MOD .. "+Control+E", EMOJI)
key(MOD .. "+P", CLIPBOARD)
key(MOD .. "+Control+V", CLIPBOARD)
key(ALT .. "+Tab", SWITCH_WINDOWS)
key(CAG .. "+Delete", SWITCH_WINDOWS)
key(CAG .. "+P", raycast("snippets/search-snippets"))
key(MOD .. "+Grave", wm.cmd.toggleQuakeTerminal())
key(MOD .. "+Control+Delete", wm.cmd.toggleQuakeTerminal())
key(MOD .. "+Shift+Escape", wm.cmd.toggleShortcutPause())
key(MOD .. "+Escape", wm.act.launch({ "/usr/bin/pmset", "displaysleepnow" }))

-- The Mullion bar's actions (shell/shell.luau; its docs/shortcuts.md): Now Playing,
-- microphone mute, join the current meeting (the call link mullion-helper reads),
-- System Stats.
local function shellTrigger(widget: string, name: string)
    return function() wm.dispatch("shell", "trigger", widget, name) end
end
key(MOD .. "+M", shellTrigger("live", "media"))
key(MOD .. "+Shift+M", shellTrigger("controls", "mic-mute"))
key(MOD .. "+Control+M", shellTrigger("live", "join"))
key(MOD .. "+I", function() wm.dispatch("shell", "toggle", "system-stats") end)

-- Screenshots.
key(MOD .. "+S", shot("-i"))
key(MOD .. "+Shift+S", shot("-i -W"))
key(MOD_ALT .. "+Shift+S", shot(""))
key(MOD .. "+Control+Tab", wm.act.launch({ "/usr/bin/open", "-a", "Screenshot" }))

-- Apps and scratchpads.
key(CAG .. "+J", focusOrLaunch(byBundle(TERMINALS), function() wm.openApp(GHOSTTY) end), WINDOW_READS)
key(CAG .. "+K", focusOrLaunch(byBundle(BROWSERS), function() wm.openApp(BRAVE) end), WINDOW_READS)
key(CAG .. "+O", focusOrLaunch(byBundle({ "md.obsidian" }), function() wm.openApp("md.obsidian") end), WINDOW_READS)
key(CAG .. "+L", focusOrLaunch(byName("Excalidraw"), function() open("Excalidraw") end), WINDOW_READS)
key(CAG .. "+Y", focusOrLaunch(byName("YouTube"), function() open("YouTube") end), WINDOW_READS)
key(MOD .. "+Shift+Y", focusOrLaunch(byName("YouTube"), function() open("YouTube") end), WINDOW_READS)
key(MOD .. "+Shift+Return", newGhostty, WINDOW_READS)
key(MOD .. "+Control+H", scratch(SCRATCH[1]), WINDOW_READS)
key(CAG .. "+E", scratch(SCRATCH[2]), WINDOW_READS)
key(CAG .. "+M", scratch(SCRATCH[3]), WINDOW_READS)
key(CAG .. "+T", scratch(SCRATCH[4]), WINDOW_READS)
key(CAG .. "+Quote", scratch(SCRATCH[5]), WINDOW_READS)
key(CAG .. "+A", scratch(SCRATCH[5]), WINDOW_READS)
key(MOD .. "+Control+A", scratch(SCRATCH[5]), WINDOW_READS)
key(CAG .. "+H", scratch(SCRATCH[6]), WINDOW_READS)
key(CAG .. "+G", scratch(SCRATCH[7]), WINDOW_READS)
key(CAG .. "+C", scratch(SCRATCH[8]), WINDOW_READS)
key(MOD .. "+Control+T", scratch(SCRATCH[9]), WINDOW_READS)
key(MOD .. "+Shift+G", sh('exec "$HOME/.local/bin/ghostty-ssh" goliath'))
key(MOD .. "+Shift+D", sh('exec "$HOME/.local/bin/ghostty-ssh" david'))
key(MOD .. "+Shift+B", wm.act.openApp(BRAVE))
key(MOD_ALT .. "+Shift+B", wm.act.launch({ "/usr/bin/open", "-nb", BRAVE, "--args", "--incognito" }))
key(MOD .. "+Shift+Slash", wm.act.openApp("com.1password.1password"))
key(MOD_ALT .. "+Shift+A", url("https://grok.com"))
key(MOD .. "+Shift+C", url("https://app.hey.com/calendar/weeks/"))
key(MOD_ALT .. "+Shift+E", url("https://app.hey.com/messages/new?display=standalone&new_window=true"))
key(MOD_ALT .. "+Shift+G", url("https://web.whatsapp.com/"))
key(MOD .. "+Control+Shift+G", url("https://messages.google.com/web/conversations"))
key(MOD .. "+Shift+X", url("https://x.com/"))
key(MOD_ALT .. "+Shift+X", url("https://x.com/compose/post"))

-- Focus.
local TAB_READS = { reads = { "workspaceWindows", "workspaces", "details", "columns" } }
key(MOD .. "+H", tabFocus("left"), TAB_READS)
key(MOD .. "+L", tabFocus("right"), TAB_READS)
key(MOD .. "+J", byLayout(wm.cmd.focusWindowOrWorkspaceDown(), wm.cmd.focus("down")))
key(MOD .. "+K", byLayout(wm.cmd.focusWindowOrWorkspaceUp(), wm.cmd.focus("up")))
key(MOD .. "+Left Arrow", wm.cmd.focus("left"))
key(MOD .. "+Right Arrow", wm.cmd.focus("right"))
key(MOD .. "+Up Arrow", wm.cmd.focus("up"))
key(MOD .. "+Down Arrow", wm.cmd.focus("down"))
key(MOD .. "+Tab", byLayout(wm.cmd.focus("up-or-right"), wm.cmd.focusWindow("down-or-top")))
key(MOD .. "+Shift+Tab", byLayout(wm.cmd.focus("down-or-left"), wm.cmd.focusWindow("up-or-bottom")))
key(MOD .. "+Delete", wm.cmd.toggleOverview())
key(MOD_ALT .. "+Tab", wm.cmd.focusWindow("down-or-top"))
key(MOD .. "+Control+Right Arrow", wm.cmd.focusWindow("down-or-top"))
key(MOD_ALT .. "+Shift+Tab", wm.cmd.focusWindow("up-or-bottom"))
key(MOD .. "+Control+Left Arrow", wm.cmd.focusWindow("up-or-bottom"))
key(MOD .. "+O", focusSwap, { reads = { "monitors" } })
key(MOD .. "+Control+J", wm.cmd.focusMonitor("next"))
key("Control+" .. ALT .. "+Tab", wm.cmd.focusMonitor("next"))
key(MOD .. "+Control+K", wm.cmd.focusMonitor("prev"))
key("Control+" .. ALT .. "+Shift+Tab", wm.cmd.focusMonitor("prev"))

-- Move. Shift+H/L consume or expel, then cross to the next display (moveCrossesMonitorAtEdge).
key(MOD .. "+Shift+H", wm.cmd.move("left"))
key(MOD .. "+Shift+L", wm.cmd.move("right"))
key(MOD .. "+Shift+J", followed(wm.cmd.moveColumnToWorkspace("down"), wm.cmd.moveToWorkspace("down")), TILED_READS)
key(MOD .. "+Shift+K", followed(wm.cmd.moveColumnToWorkspace("up"), wm.cmd.moveToWorkspace("up")), TILED_READS)
key(MOD .. "+Control+Shift+H", tiled(wm.cmd.moveColumnToFirst()), TILED_READS)
key(MOD .. "+Control+Shift+L", tiled(wm.cmd.moveColumnToLast()), TILED_READS)
key(MOD .. "+Shift+Left Arrow", wm.cmd.moveColumn("left"))
key(MOD .. "+Shift+Right Arrow", wm.cmd.moveColumn("right"))
key(MOD .. "+Shift+Up Arrow", wm.cmd.moveWindowUp())
key(MOD .. "+Shift+Down Arrow", wm.cmd.moveWindowDown())
key(MOD .. "+Shift+O", focusMove, MONITOR_READS)
key(MOD .. "+Control+Shift+J", toMonitor(1), MONITOR_READS)
key(MOD .. "+Control+Shift+K", toMonitor(-1), MONITOR_READS)
key(MOD .. "+Control+Shift+Left Arrow", followed(wm.cmd.moveToMonitor("left")))
key(MOD .. "+Control+Shift+Right Arrow", followed(wm.cmd.moveToMonitor("right")))
key(MOD .. "+Control+Shift+Up Arrow", followed(wm.cmd.moveToMonitor("up")))
key(MOD .. "+Control+Shift+Down Arrow", followed(wm.cmd.moveToMonitor("down")))
key(MOD_ALT .. "+Shift+Left Arrow", workspaceTo("left"))
key(MOD_ALT .. "+Shift+Right Arrow", workspaceTo("right"))
key(MOD_ALT .. "+Shift+Up Arrow", workspaceTo("up"))
key(MOD_ALT .. "+Shift+Down Arrow", workspaceTo("down"))
key(MOD .. "+Control+O", swapMonitors, { reads = { "monitors", "frames", "details" } })

-- Size and state.
key(MOD .. "+R", wm.cmd.cycleSize("forward"))
key(MOD .. "+Shift+R", wm.cmd.cycleSize("backward"))
key(ALT .. "+Shift+H", tiled(wm.cmd.setContainerPrimarySpan("-10%"), wm.cmd.resize("horizontal", "shrink")), TILED_HELD)
key(ALT .. "+Shift+L", tiled(wm.cmd.setContainerPrimarySpan("+10%"), wm.cmd.resize("horizontal", "grow")), TILED_HELD)
key(MOD .. "+Comma", tiled(wm.cmd.setContainerPrimarySpan("-10%"), wm.cmd.resize("horizontal", "shrink")), TILED_HELD)
key(MOD .. "+Period", tiled(wm.cmd.setContainerPrimarySpan("+10%"), wm.cmd.resize("horizontal", "grow")), TILED_HELD)
key(ALT .. "+Shift+J", tiled(wm.cmd.setWindowSecondarySpan("-10%"), wm.cmd.resize("vertical", "shrink")), TILED_HELD)
key(ALT .. "+Shift+K", tiled(wm.cmd.setWindowSecondarySpan("+10%"), wm.cmd.resize("vertical", "grow")), TILED_HELD)
key(MOD .. "+Minus", tiled(wm.cmd.setContainerPrimarySpan("-5%"), wm.cmd.resize("horizontal", "shrink")), TILED_HELD)
key(MOD .. "+Equal", tiled(wm.cmd.setContainerPrimarySpan("+5%"), wm.cmd.resize("horizontal", "grow")), TILED_HELD)
key(MOD .. "+Shift+Minus", tiled(wm.cmd.setWindowSecondarySpan("-5%"), wm.cmd.resize("vertical", "shrink")), TILED_HELD)
key(MOD .. "+Shift+Equal", tiled(wm.cmd.setWindowSecondarySpan("+5%"), wm.cmd.resize("vertical", "grow")), TILED_HELD)
key(ALT .. "+H", nudge(-50, 0), NUDGE_OPTS)
key(ALT .. "+J", nudge(0, -50), NUDGE_OPTS)
key(ALT .. "+K", nudge(0, 50), NUDGE_OPTS)
key(ALT .. "+L", nudge(50, 0), NUDGE_OPTS)
key(MOD .. "+F", widthCycle, { reads = { "workspaceWindows", "details" } })
key(MOD_ALT .. "+F", tiled(wm.cmd.toggleContainerFullPrimarySpan(), wm.cmd.toggleFullscreen()), TILED_READS)
key(ALT .. "+Shift+Space", tiled(wm.cmd.toggleContainerFullPrimarySpan(), wm.cmd.toggleFullscreen()), TILED_READS)
key(MOD .. "+Shift+F", wm.cmd.toggleNativeFullscreen())
key(MOD .. "+Control+F", wm.cmd.toggleFullscreen()) -- fills the display, over the bar
key(MOD .. "+C", squareOrCenter, FRAME_READS)
key(MOD .. "+T", wm.cmd.toggleFocusedWindowFloating())
key(MOD .. "+Shift+P", pip, FRAME_READS)
key(MOD .. "+W", wm.cmd.toggleWorkspaceLayout())
key(MOD .. "+Control+Shift+C", function()
    centerAll = not centerAll
    wm.notify("Always center " .. (if centerAll then "on" else "off"))
end)
key(MOD .. "+D", tiled(nil, wm.cmd.toggleSplit()), TILED_READS)
key(MOD .. "+G", tiled(wm.cmd.toggleColumnTabbed()), TILED_READS)
key(MOD .. "+Q", close(false), WINDOW_READS)
key(MOD .. "+Shift+Q", close(true), WINDOW_READS)

-- Workspaces: slot N on the display in use.
for n = 1, 9 do
    local digit = tostring(n)
    key(MOD .. "+" .. digit, switchSlot(n), SLOT_READS)
    key(MOD .. "+Shift+" .. digit, moveSlot(n, true), SLOT_READS)
    key(MOD_ALT .. "+Shift+" .. digit, moveSlot(n, false), SLOT_READS)
end
for n, letter in { "Q", "W", "E", "R", "Y", "U", "I", "O" } do
    key(ALT .. "+" .. letter, switchSlot(n), SLOT_READS)
    key(ALT .. "+Shift+" .. letter, moveSlot(n, true), SLOT_READS)
end
