-- The clock tile, in place of Mullion's (shell/mullion/widgets/clock), with
-- one typographic scale: the hour, the minutes and the day of the month in
-- one size and weight, the meridiem and the weekday in one small size and the
-- secondary colour. Mullion's set the hour bold and the minutes light, with the
-- day larger than the weekday above it. The panel (the month, the next
-- meeting's card, events and reminders) is the style's own lib/calendar.
-- Options: settings.luau (Mullion's: date, icon, events, reminders).

local look = require("../lib/look")
local calendar = require("../lib/calendar")

local function parts(ctx)
    -- data.clock is the locale's short time: "20:05", "8:05 PM", "下午8:05".
    local before, hour, minute, after =
        string.match(string.gsub(ctx.data.clock, "\u{202F}", " "), "^(.-)%s*(%d+)[:.](%d%d)%s*(.-)$")
    local meridiem = if before and before ~= "" then before else after
    if not hour then
        hour, minute, meridiem = os.date("%H"), os.date("%M"), ""
    end
    return { hour = tostring(tonumber(hour)), minute = minute,
        meridiem = if meridiem ~= "" then string.upper(meridiem) else nil,
        showDate = ctx.select("settings", "date") ~= false }
end

-- The day, worked out once per date (ctx.data.date changes at midnight with
-- the clock), so drawing reads no time and the tile redraws once a minute.
local day = { date = nil :: string?, weekday = "", monthDay = "" }
local function dayParts(ctx)
    local date = ctx.data.date
    if day.date ~= date then
        local now = os.time()
        day.date = date
        day.weekday = string.upper(ctx.format.date(now, "EEE") or "")
        day.monthDay = ctx.format.date(now, "d") or ""
    end
    return day.weekday, day.monthDay
end

function render(ctx)
    local m = parts(ctx)
    local vertical = ctx.select("bar", "style", "vertical")
    local height = ctx.select("bar", "style", "height") or 40
    local digits = math.round(height * 0.34)
    local small = math.max(9, math.round(height * 0.22))
    local function big(text)
        return look.text{ text = text, size = digits, weight = "semibold", style = "rounded" }
    end
    local function label(text)
        return look.text{ text = text, size = small, weight = "semibold", color = "secondaryForeground" }
    end
    local props = { onClick = ui.popout, help = ctx.data.date .. " " .. ctx.data.clock }
    if vertical then
        -- Each line its own child: the style's button stacks several children
        -- in a pill (one child would be squeezed into a circle).
        props[#props + 1] = big(m.hour)
        props[#props + 1] = big(m.minute)
        if m.meridiem then
            props[#props + 1] = label(m.meridiem)
        end
        if m.showDate then
            local weekday, monthDay = dayParts(ctx)
            props[#props + 1] = ui.box{ w = math.round(height * 0.4), h = 1, fill = "foreground/0.16" }
            props[#props + 1] = label(weekday)
            props[#props + 1] = big(monthDay)
        end
    else
        local row = { gap = 6, center = true }
        if m.showDate then
            row[#row + 1] = label(ctx.data.date)
        end
        row[#row + 1] = big(m.hour .. ":" .. m.minute)
        if m.meridiem then
            row[#row + 1] = label(m.meridiem)
        end
        props[1] = ui.row(row)
    end
    return look.bar(ctx, props)
end

function popout(ctx)
    return calendar.popout(ctx)
end
