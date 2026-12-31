-- OmniWM's weather widget (default/widgets/weather), drawn as one circular tile:
-- the condition symbol over the temperature, packed into a single child so the
-- style's bar button (Mullion's glass) keeps it a circle like the one-symbol
-- tiles, where symbol and caption as two children make it an oval. The panel
-- is OmniWM's (lib/weather.luau, in the style's look). The location is the
-- top-level `weather` table in shell.luau.

local look = require("../lib/look")
local weather = require("../lib/weather")

local function glyphSize(ctx)
    return if look.controlGlyph then look.controlGlyph * look.scale(ctx) else look.px(ctx, "symbol")
end

function render(ctx)
    local message = weather.accessMessage(ctx)
    if message then
        return look.bar(ctx, { onClick = ui.popout, symbol = "cloud.slash", help = message })
    end
    local state = weather.state(ctx)
    if not state then
        return ui.box{ w = 0, h = 0 }
    end
    local vertical = ctx.select("bar", "style", "vertical")
    local caption = look.text{ text = state.temp, size = if vertical then 10 else 13 * look.scale(ctx),
        weight = "semibold", color = "secondaryForeground" }
    local glyph = look.glyph{ name = state.symbol, size = glyphSize(ctx) }
    local content = if vertical
        then ui.column{ gap = 1, center = true, glyph, caption }
        else ui.row{ gap = 4, center = true, glyph, caption }
    return look.bar(ctx, { onClick = ui.popout, help = state.condition, content })
end

function popout(ctx)
    return weather.popout(ctx)
end
