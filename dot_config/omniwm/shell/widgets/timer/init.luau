-- A countdown timer for the bar, drawn as a radial ring: the arc is the time
-- left and drains clockwise from twelve o'clock, easing from one second to the
-- next (OmniShell animates an open arc's sweep). Inside the ring: a timer
-- symbol at rest, the minutes left (seconds in the last minute, hours past
-- one), a pause symbol while paused, a red bell when done. Click for the panel
-- (the same ring, large, with presets, pause, add time and reset); right-click
-- starts the step, or adds it while running. Options: settings.luau. Drawn
-- with the active style's look (Mullion's glass circle and panel).
--
-- One timer for every display: its state lives in the widget's durable store,
-- so it survives reloads and restarts, and the deadline is a Unix time, so
-- nothing has to tick while OmniWM is away. The tile reads `seconds` only while
-- running (or done, until dismissed), so an idle or paused timer never redraws.

interval = 1

local look = require("../lib/look")

local KEY = "timer"
local MAX = 24 * 60 * 60

-- A ring in a 24-unit box, and an arc of it from twelve o'clock clockwise.
local RING = "M12 2.5 A9.5 9.5 0 1 1 12 21.5 A9.5 9.5 0 1 1 12 2.5"

local function arc(fraction)
    if fraction >= 0.999 then
        return RING
    end
    local angle = math.max(fraction, 0.001) * 2 * math.pi
    return string.format("M12 2.5 A9.5 9.5 0 %d 1 %.3f %.3f", if angle > math.pi then 1 else 0,
        12 + 9.5 * math.sin(angle), 12 - 9.5 * math.cos(angle))
end

local function settings(ctx)
    local s = ctx.data.settings or {}
    local presets = {}
    for digits in string.gmatch(tostring(s.presets or "5, 15, 25, 50"), "%d+") do
        local minutes = tonumber(digits)
        if minutes and minutes >= 1 and minutes <= 1440 and #presets < 6 then
            presets[#presets + 1] = minutes
        end
    end
    local label = if type(s.label) == "string" and s.label ~= "" then s.label else "Timer"
    local step = if type(s.step) == "number" then math.clamp(math.floor(s.step), 1, 60) else 5
    return { presets = presets, label = label, step = step }
end

local function load()
    local record = omniwm.store.get(KEY)
    if type(record) == "table" and (record.status == "running" or record.status == "paused") then
        return table.clone(record)
    end
    return { status = "idle" }
end

local function save(ctx, record)
    local ok, err = omniwm.store.set(KEY, record)
    ctx.state.error = if ok then nil else "Not saved: " .. tostring(err)
end

-- Seconds left (0 once done) and whether the timer has run out.
local function left(record, now)
    if record.status == "running" then
        local remaining = record.deadline - now
        return math.max(0, remaining), remaining <= 0
    end
    if record.status == "paused" then
        return record.remaining, false
    end
    return 0, false
end

local function clock(seconds)
    seconds = math.max(0, math.ceil(seconds))
    if seconds >= 3600 then
        return string.format("%d:%02d:%02d", seconds // 3600, seconds % 3600 // 60, seconds % 60)
    end
    return string.format("%d:%02d", seconds // 60, seconds % 60)
end

-- What fits inside the tile's ring: minutes, seconds in the last minute, hours past one.
local function glance(seconds)
    seconds = math.max(0, math.ceil(seconds))
    if seconds >= 3600 then
        return string.format("%dh", seconds // 3600)
    elseif seconds >= 60 then
        return tostring(math.ceil(seconds / 60))
    end
    return seconds .. "s"
end

-- The side of a one-symbol tile: Mullion's pill width (glass.pillWidth: the
-- bar's thickness less 4 pt and its inset), so the ring fills the glass circle.
local function side(ctx)
    local height = ctx.select("bar", "style", "height") or 40
    local inset = if height < 40 then 4 elseif height < 44 then 6 else 8
    return math.max(16, height - 4 - inset)
end

-- A ring of `size` points: the track, the arc of what's left, the centre.
local function ring(size, fraction, color, stroke, center)
    local layers = { w = size, h = size,
        ui.path{ w = size, h = size, viewBox = { 0, 0, 24, 24 }, d = RING, border = "foreground/0.16",
            borderWidth = stroke } }
    if fraction > 0 then
        layers[#layers + 1] = ui.path{ key = "arc", w = size, h = size, viewBox = { 0, 0, 24, 24 },
            d = arc(fraction), border = color, borderWidth = stroke, animate = "ease" }
    end
    layers[#layers + 1] = center
    return ui.stack(layers)
end

local function start(ctx, seconds)
    seconds = math.clamp(seconds, 1, MAX)
    save(ctx, { status = "running", deadline = os.time() + seconds, duration = seconds })
end

-- Adding time also lengthens the ring's span, so the arc grows instead of
-- jumping past full.
local function add(ctx, seconds)
    local record = load()
    local _, done = left(record, os.time())
    if record.status == "idle" or done then
        start(ctx, seconds)
    elseif record.status == "running" then
        record.deadline = math.min(record.deadline + seconds, os.time() + MAX)
        record.duration = math.min((record.duration or 0) + seconds, MAX)
        save(ctx, record)
    else
        record.remaining = math.min(record.remaining + seconds, MAX)
        record.duration = math.min((record.duration or 0) + seconds, MAX)
        save(ctx, record)
    end
end

local function pauseOrResume(ctx)
    local record = load()
    local now = os.time()
    local remaining, done = left(record, now)
    if record.status == "running" and not done then
        save(ctx, { status = "paused", remaining = remaining, duration = record.duration })
    elseif record.status == "paused" then
        save(ctx, { status = "running", deadline = now + record.remaining, duration = record.duration })
    end
end

local function reset(ctx)
    save(ctx, { status = "idle" })
end

-- `omniwmctl shell trigger timer <name> [value]`, for keys and scripts:
-- start <minutes>, pause, resume, reset. It runs once per display, so each
-- name only sets a state (no toggles, no adding).
function trigger(ctx, event)
    local record = load()
    if event.name == "start" then
        local minutes = tonumber(event.value)
        if minutes and minutes > 0 then
            local deadline = os.time() + math.clamp(math.round(minutes * 60), 1, MAX)
            if not (record.status == "running" and math.abs(record.deadline - deadline) <= 1) then
                start(ctx, deadline - os.time())
            end
        end
    elseif event.name == "pause" and record.status == "running" then
        pauseOrResume(ctx)
    elseif event.name == "resume" and record.status == "paused" then
        pauseOrResume(ctx)
    elseif event.name == "reset" and record.status ~= "idle" then
        reset(ctx)
    end
end

-- The timer's look at `now`: the arc's fraction and colour, the centre's text
-- or symbol, and the tooltip.
local function face(record, now)
    local remaining, done = left(record, now)
    if record.status == "idle" then
        return { fraction = 0, symbol = "timer" }
    elseif done then
        return { fraction = 1, color = "error", symbol = "bell.fill", tint = "error", done = true }
    end
    local fraction = if record.duration and record.duration > 0 then remaining / record.duration else 1
    if record.status == "paused" then
        return { fraction = fraction, color = "secondaryForeground", symbol = "pause.fill",
            remaining = remaining }
    end
    return { fraction = fraction, color = "accent", text = glance(remaining), remaining = remaining }
end

function render(ctx)
    local s = settings(ctx)
    local record = load()
    local now = if record.status == "running" then ctx.select("seconds") or os.time() else os.time()
    local f = face(record, now)
    local size = side(ctx)
    local stroke = math.max(2, size / 12)
    local center = if f.text
        then look.text{ text = f.text, size = math.round(size * 0.36), weight = "semibold" }
        else look.glyph{ name = f.symbol, size = math.round(size * 0.42), color = f.tint or "secondaryForeground" }
    return look.bar(ctx, {
        onClick = ui.popout,
        onRightClick = function(next)
            add(next, s.step * 60)
        end,
        help = if f.done then s.label .. ": done"
            elseif f.remaining then s.label .. ": " .. clock(f.remaining) .. " left"
            else s.label,
        -- One child, so the style's button keeps it a circle.
        ring(size, f.fraction, f.color or "accent", stroke, center),
    })
end

local function button(text, onClick, opts)
    opts = opts or {}
    return ui.row{
        h = 30, grow = opts.grow, radius = 8, align = "center",
        fill = if opts.primary then "accent" else "foreground/0.08",
        hover = if opts.primary then "accent/0.85" else "foreground/0.14",
        onClick = onClick, help = opts.help,
        ui.box{ w = 10, h = 1 },
        look.text{ text = text, size = 13, weight = "semibold",
            color = if opts.primary then "accentForeground" else "foreground" },
        ui.box{ w = 10, h = 1 },
    }
end

function popout(ctx)
    local s = settings(ctx)
    local record = load()
    local now = if record.status == "running" then ctx.select("seconds") or os.time() else os.time()
    local f = face(record, now)
    local idle = record.status == "idle"

    local readout = ui.column{ gap = 2, center = true,
        look.text{ text = if idle then "Ready" elseif f.done then "Done" else clock(f.remaining), size = 26,
            weight = "semibold", color = if f.done then "error" elseif record.status == "paused" then
                "secondaryForeground" else nil },
        look.text{ text = s.label, size = 11, weight = "medium", color = "secondaryForeground" },
    }
    local rows = {
        ui.row{ align = "center", ring(150, f.fraction, f.color or "accent", 1.4, readout) },
    }

    local presets = { gap = 6 }
    for _, minutes in s.presets do
        presets[#presets + 1] = button(minutes .. "m", function(next) start(next, minutes * 60) end,
            { grow = 1, help = "Start " .. minutes .. " minutes" })
    end
    rows[#rows + 1] = ui.row(presets)

    local controls = { gap = 6 }
    if not idle and not f.done then
        controls[#controls + 1] = button(if record.status == "paused" then "Resume" else "Pause",
            pauseOrResume, { grow = 1, primary = true })
    end
    controls[#controls + 1] = button("+" .. s.step .. "m", function(next) add(next, s.step * 60) end, { grow = 1 })
    if not idle then
        controls[#controls + 1] = button(if f.done then "Dismiss" else "Reset", reset, { grow = 1 })
    end
    rows[#rows + 1] = ui.row(controls)

    if ctx.state.error then
        rows[#rows + 1] = look.text{ text = ctx.state.error, size = 11, color = "error" }
    end
    rows.w = 260
    return look.panel(ctx, rows)
end
