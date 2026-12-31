--!strict
-- SPDX-License-Identifier: GPL-2.0-only
-- Copyright (C) 2026 olujicz
--
-- Copied from Mullion 0.13.1 (shell/mullion/lib/mullion/glass.luau); files in
-- the shell folder's lib/ win over the style's. One change, TINT and
-- COLUMN_TINT below: Mullion's ~72% tint reads as grey frosted glass over the
-- fog of the Hazy Peak wallpaper (the weather tile) and as clear glass over its
-- dark forest, so tiles a few points apart looked different. A 90% tint of the
-- weather tile's grey gives every capsule that look over either. Re-copy and
-- re-apply after a Mullion update.
--
-- Mullion's Liquid Glass: the capsules, their colours, sizes and motion,
-- shared by the workspace hooks (workspace-hooks.luau), the bottom pills
-- and tiles (pills.luau) and the skin itself (lib/look.luau).

local glass = {}

-- Liquid Glass, like macOS 27: the bar itself is transparent
-- (transparentBackground in shell.luau), and the workspaces and the bottom
-- controls float directly over the wallpaper on native Liquid Glass capsules
-- (NSGlassEffectView). The material draws its own specular rim and shadow;
-- manual borders or shadows on top double the rim at the corners.
-- The tint under the glyphs follows the appearance. Primary glyphs use crisp
-- monochrome foreground vibrancy (HIG: monochrome symbols on Liquid Glass),
-- so the glass stays luminous while remaining readable even over bright white
-- wallpapers in Dark Mode. The tall workspace column crosses the most
-- wallpaper and takes a slightly steadier tint.
-- Over-wallpaper Liquid Glass tint (#ECECEC ~40% light). Over a bright
-- wallpaper the glass adds almost nothing, so the fill alone sets the colour:
-- the dark tint is dense enough (~72%) to keep white glyphs at 4.5:1 over a
-- white wallpaper, and close enough to a dark wallpaper that it barely
-- changes there. The column takes the steadier one.
local TINT = table.freeze({ light = "#ECECECE6", dark = "#59595BE6" })
local COLUMN_TINT = TINT
-- Over-window Liquid Glass tint when the bar auto-hides and slides directly
-- over app windows instead of resting over wallpaper: near-opaque smoked
-- frosted glass (~96%) modeled on macOS 27's Popovers/Sidebars so bright
-- icons and text underneath (vertical browser tabs, editors) never bleed
-- through the capsule rim or Live orb gutter. The column takes it too.
local OVER_WINDOW_TINT = table.freeze({ light = "#F5F5F7F5", dark = "#16161AF5" })
local OVER_WINDOW_RIM = table.freeze({ light = "#00000026", dark = "#FFFFFF2B" })
local OVER_WINDOW_SHADOW = table.freeze({ light = "shadow/0.25", dark = "shadow/0.65" })
local OVER_WINDOW_SHADOW_OFFSET = table.freeze({ x = 0, y = 3 })
local POPOVER_TINT = table.freeze({ light = "background/0.32", dark = "background/0.22" })
local SELECTION_TINT = table.freeze({ light = "accent/0.82", dark = "accent/0.58" })
-- Active workspace lens over Liquid Glass: neutral frosted glass lens with
-- an accent symbol in both Dark and Light Mode (unified neutral glass
-- language inspired by the macOS 27 Sidebar) so colorful app icons stay
-- crisp without clashing against a tint wash. Displays without keyboard
-- focus step down to a softer neutral lens so accent color and the Dock
-- focus dot always mark where keyboard input goes.
local SIDEBAR_TINT = table.freeze({ light = "foreground/0.09", dark = "foreground/0.12" })
local SIDEBAR_AWAY_TINT = table.freeze({ light = "foreground/0.07", dark = "foreground/0.06" })
local SIDEBAR_RIM = table.freeze({ light = "foreground/0.14", dark = "foreground/0.16" })
local SIDEBAR_AWAY_RIM = table.freeze({ light = "foreground/0.08", dark = "foreground/0.07" })
-- Stronger lens contrast when auto-hide reveals the bar over app windows.
local OVER_WINDOW_SIDEBAR_TINT = table.freeze({ light = "foreground/0.15", dark = "foreground/0.19" })
local OVER_WINDOW_SIDEBAR_AWAY_TINT = table.freeze({ light = "foreground/0.09", dark = "foreground/0.10" })
local OVER_WINDOW_SIDEBAR_RIM = table.freeze({ light = "foreground/0.22", dark = "foreground/0.26" })
local OVER_WINDOW_SIDEBAR_AWAY_RIM = table.freeze({ light = "foreground/0.12", dark = "foreground/0.12" })
local SIDEBAR_ACTIVE_SYMBOL = table.freeze({ light = "accent", dark = "accent" })

-- Whether the widget draws in Light Mode. Without a context or a reported
-- appearance it is Dark Mode, the look Mullion's glass is tuned for.
function glass.isLight(ctx: Context?): boolean
    return ctx ~= nil and ctx.data.appearance == "light"
end

-- ui.text's fontSmoothing for the bar's text. macOS's smoothing thickens
-- light text on dark until small letters run together, so Dark Mode draws
-- without it; dark on light is crisp with it, and thin without.
function glass.fontSmoothing(ctx: Context?): boolean
    return glass.isLight(ctx)
end

-- Whether transparent capsules are floating over app windows (autoHide on)
-- rather than resting in a reserved strip over the wallpaper.
function glass.overWindow(ctx: Context?): boolean
    return ctx ~= nil
        and ctx.select("bar", "style", "autoHide") == true
        and ctx.select("bar", "style", "transparent") ~= false
end

local function tint(ctx: Context?, tints: { read light: string, read dark: string }): string
    return if glass.isLight(ctx) then tints.light else tints.dark
end

-- Smoky appearance-aware tint for Liquid Glass popovers and floating Control
-- Center modules so white typography stays crisp over code or bright windows.
function glass.popoverTint(ctx: Context?): string
    return tint(ctx, POPOVER_TINT)
end

-- A pop-up panel's padding (look.panel), and the width of a panel whose
-- content is `content` wide: the content and the padding on both sides.
glass.PANEL_PAD = 14
-- The height of a header or section label with a round button in it, which is
-- the button's own: Back, Open Calendar, New Reminder, Scan for Networks.
glass.HEADER_H = 24
-- The gaps in a panel: between its sections, and from a section's label to
-- its rows (which carry ROW_BLEED of their own) or to a control.
glass.PANEL_GAP = 10
glass.ROWS_GAP = 2
glass.CONTROL_GAP = 4
function glass.panelOuter(content: number): number
    return content + 2 * glass.PANEL_PAD
end
-- Primary bar symbols in monochrome foreground vibrancy; captions and hints
-- step down to secondaryForeground for clear two-level hierarchy.
-- The macOS 27 UI Kit's toolbar symbols on glass are white 96% in Dark Mode
-- and #363636 (black ~79%) in Light Mode.
local IDLE_SYMBOL_PAIR = table.freeze({ light = "foreground/0.80", dark = "foreground/0.96" })
glass.IDLE_HINT = "secondaryForeground"

function glass.idleSymbol(ctx: Context?): string
    return tint(ctx, IDLE_SYMBOL_PAIR)
end

-- Motion, after the taut Liquid Glass feel of macOS 27 Control Center and Dock:
-- crisp springs instead of fixed fades; buttons dip slightly while held.
glass.SPRING = table.freeze({ response = 0.26, bounce = 0.14 }) :: Spring
glass.GENTLE = table.freeze({ response = 0.24, bounce = 0.08 }) :: Spring
-- Makes props a circle `size` across (w, h and radius), for round buttons
-- and discs.
function glass.circle(size: number, props: any): any
    props.w, props.h, props.radius = size, size, size / 2
    return props
end

-- How far a control shrinks while held, by kind: rows and cards dip least,
-- buttons more, and small icons and glyphs the most (glass.pressable's default).
glass.PRESS_ROW = 0.98
glass.PRESS_BUTTON = 0.96
glass.PRESS = 0.94

-- Pixels per point on the display a widget is drawn on; without a context or
-- a reading, Retina.
function glass.displayScale(ctx: Context?): number
    return ctx and ctx.select("bar", "scale") :: number? or 2
end

-- One pixel, in points: 1 pt at 1x, 0.5 pt on Retina. Half a pixel blurs into
-- a faint, broken edge.
function glass.hairlineFor(ctx: Context?): number
    return 1 / glass.displayScale(ctx)
end

-- `length` in whole pixels of that display. OmniWM puts text and symbols on
-- whole pixels at 1x but not boxes, so a half point above a rule smears it
-- over two rows.
function glass.px(ctx: Context?, length: number): number
    local scale = glass.displayScale(ctx)
    return math.round(length * scale) / scale
end

-- The size nearest `length` that centres in `frame` on whole pixels at 1x: a
-- 17 pt glyph in a 36 pt tile starts half a pixel in, so every straight edge
-- smears over two. Between two sizes the larger wins. Retina keeps `length`.
function glass.centred(ctx: Context?, length: number, frame: number): number
    if glass.displayScale(ctx) >= 2 then
        return length
    end
    return frame - 2 * math.ceil((frame - length) / 2 - 0.5)
end

-- The bar's thickness in points; `default` (48, Mullion's vertical bar)
-- without a context or a reading.
function glass.barHeight(ctx: Context?, default: number?): number
    return ctx and ctx.select("bar", "style", "height") :: number? or default or 48
end

-- Hairline dividers between sections of a panel, and in the bottom pills.
glass.SEPARATOR = "foreground/0.16"
local OVER_WINDOW_SEPARATOR = "foreground/0.26"

-- Light glass needs a firmer rule to show at all.
local LIGHT_SEPARATOR = "foreground/0.22"

-- A divider's colour inside a pop-up panel, which never floats over windows.
function glass.panelSeparator(ctx: Context?): string
    return if glass.isLight(ctx) then LIGHT_SEPARATOR else glass.SEPARATOR
end

function glass.separatorFor(ctx: Context?): string
    return if glass.overWindow(ctx)
        then OVER_WINDOW_SEPARATOR
        elseif glass.isLight(ctx) then LIGHT_SEPARATOR
        else glass.SEPARATOR
end

-- Opacity of an empty workspace tile: quieter over wallpaper, firmer when
-- floating over app windows in auto-hide.
function glass.emptyWorkspaceOpacity(ctx: Context?): number
    return if glass.overWindow(ctx) then 0.70 else 0.62
end

-- The corner radius scale for panel content: chip (badges, small tags,
-- title buttons), row (list rows, menu rows), card (cards, Control Center
-- modules, artwork), panel (pop-up panels). Cards sit well inside the panel's
-- 20 pt corners so they nest instead of pinching them. Circles and capsules
-- use half their height (glass.circle), and concentric radii derive from
-- these (outer less the inset).
glass.RADIUS = table.freeze({ chip = 6, row = 8, card = 12, panel = 20 })
-- The skin's base sizes (look.size, scaled by bar height / 32): see look.luau.
glass.SIZE = table.freeze({ icon = 16.5, slot = 19.5, barSymbol = 12, symbol = 12 })

-- Neutral fills for controls on a panel: control for small buttons, toolbar
-- groups and placeholders, strong for round buttons and off badges.
-- glass.raise steps hover and press up from these.
glass.FILL = table.freeze({ control = "foreground/0.08", strong = "foreground/0.12" })

-- The subtle fill of a card or module inside a glass popover (look.group,
-- Control Center's modules). Nested Liquid Glass would double
-- the rim, so cards inside a panel are plain fills on the panel's glass.
glass.CARD_FILL = "foreground/0.05"
-- Light glass needs a firmer fill for a card to show at all.
local LIGHT_CARD_FILL = "foreground/0.07"
function glass.cardFill(ctx: Context?): string
    return if glass.isLight(ctx) then LIGHT_CARD_FILL else glass.CARD_FILL
end

-- Gives props that card look: its fill and corners, unless it has its own.
function glass.card(ctx: Context?, props: any): any
    props.fill = props.fill or glass.cardFill(ctx)
    props.radius = props.radius or glass.RADIUS.card
    return props
end

-- Grey text on a panel (section labels, captions, notes, values): a step under
-- the titles in both appearances. secondaryForeground measured 3.5 to 3.9:1 on
-- light glass and 4.4:1 on dark, under the 4.5:1 small text needs; symbols need
-- 3:1 and keep it.
glass.SECONDARY_TEXT = "foreground/0.7"

-- The glyph on an off badge's grey disc: secondary on dark glass, and the
-- kit's darker over-glass symbol (#363636) on light, where secondary turns muddy.
function glass.badgeInk(ctx: Context?): string
    return if glass.isLight(ctx) then "foreground/0.78" else "secondaryForeground"
end

-- Small status text (11-13 pt) in a semantic colour. The system green, red and
-- orange fall under 3:1 on light glass, so Light Mode takes darker ones. They
-- are deeper than Apple's accessible variants, which reach only 2.9 to 3.3:1 on
-- a panel's darkest glass. Larger shapes keep the bright ones.
local LIGHT_STATUS_TEXT: { [string]: string } = table.freeze({
    success = "#005A24",
    error = "#9E0010",
    warning = "#8F2500",
}) :: any
function glass.statusText(ctx: Context?, color: string): string
    return if glass.isLight(ctx) then (LIGHT_STATUS_TEXT[color] or color) else color
end

-- A divider across a panel section: one hairline, as wide as the bar allows.
function glass.divider(ctx: Context?, width: number)
    return ui.box { w = width, h = glass.hairlineFor(ctx), fill = glass.panelSeparator(ctx), decorative = true }
end

-- A hairline inside a capsule: firmer than a panel's, as a capsule's glass
-- is darker and a fainter one vanished in Dark Mode, leaving only its gap.
local RULE, LIGHT_RULE, OVER_WINDOW_RULE = "foreground/0.28", "foreground/0.30", "foreground/0.34"

function glass.ruleFor(ctx: Context?): string
    return if glass.overWindow(ctx) then OVER_WINDOW_RULE elseif glass.isLight(ctx) then LIGHT_RULE else RULE
end

-- A capsule rule's thickness: a crisp 1 pt, the macOS 27 Dock separator's;
-- a hairline read as a gap.
local RULE_WIDTH = 1

-- An inset rule across a capsule `size` thick, 4 pt short of each side
-- (~67% of the 42 pt capsule, matching the macOS 27 Dock's 71% separator
-- proportion) and never under 10 pt long: upright (RULE_WIDTH wide)
-- between the sections of a horizontal bar, else lying across a vertical
-- one. `props` may add the box's own fill
-- (glass.SEPARATOR by default), opacity and animation.
function glass.insetRule(ctx: Context?, size: number, upright: boolean?, props: { [any]: any }?)
    local rule: { [any]: any } = props or {}
    local span = math.max(10, size - 8)
    rule.w = if upright then RULE_WIDTH else span
    rule.h = if upright then span else RULE_WIDTH
    rule.fill = rule.fill or glass.ruleFor(ctx)
    rule.decorative = true
    return ui.box(rule)
end

-- The 26 pt round badge behind a panel row's icon: filled when on (accent,
-- or onFill), grey when off. Animates fill transitions smoothly, and pulses
-- subtly when a keyed active state changes.
function glass.badge(on: boolean, child: Element, onFill: string?, pulseKey: (string | number)?)
    return ui.stack(glass.circle(26, {
        fill = if on then (onFill or "accent") else glass.FILL.strong,
        animate = glass.GENTLE,
        pulse = if on and pulseKey ~= nil then glass.bounce(pulseKey) else nil,
        child,
    }))
end

-- The bar is 48 pt wide by default (44 pt item): 36 pt inner tiles inside a
-- 42 pt Liquid Glass capsule (3 pt pad, matching macOS 27's 36x36 circular
-- toolbar buttons). Slimmer horizontal top bars (32–38 pt) tighten to a 2 pt
-- pad (24–30 pt tiles inside 28–34 pt capsules, matching macOS 27's Regular
-- and Large toolbar capsules).
local INSET, MID_INSET, SLIM_INSET = 8, 6, 4
local CAPSULE_PAD, SLIM_PAD = 3, 2
local SLIM_THRESHOLD, FULL_THRESHOLD = 40, 44

local function barInset(height: number): number
    return if height < SLIM_THRESHOLD then SLIM_INSET elseif height < FULL_THRESHOLD then MID_INSET else INSET
end

function glass.isVertical(ctx: Context?): boolean
    return ctx == nil or ctx.select("bar", "style", "vertical") ~= false
end

function glass.position(ctx: Context?): string
    return (ctx and ctx.select("bar", "style", "position")) or "left"
end

-- The screen edge the bar sits on: "left", "right", "top" or "bottom". The
-- positions by the menu bar count as the top.
local function barEdge(ctx: Context?): string
    local pos = glass.position(ctx)
    if pos == "right" or pos == "bottom" or pos == "top" then
        return pos
    elseif pos == "overlappingMenuBar" or pos == "belowMenuBar" then
        return "top"
    end
    return "left"
end

function glass.capsulePad(ctx: Context?): number
    local height = glass.barHeight(ctx)
    return if height < SLIM_THRESHOLD then SLIM_PAD else CAPSULE_PAD
end

function glass.inner(m: { item: number }): number
    return math.max(16, m.item - barInset(m.item + 4))
end

-- Inner cross-axis size of the bar pills, matching workspace metrics
-- (item = bar thickness - 4), so every capsule shares one height/width.
function glass.pillWidth(ctx: Context?): number
    local height = glass.barHeight(ctx)
    return math.max(16, math.max(16, height - 4) - barInset(height))
end

function glass.tileRadiusFor(ctx: Context?): number
    return glass.pillWidth(ctx) / 2
end

-- Label font size for horizontal bar capsules (clock, weather, battery,
-- alerts), matching macOS 27 menu bar & toolbar SF Pro 13 pt at 32 pt height.
function glass.barTextSize(ctx: Context?): number
    -- 32 pt: OmniWM's horizontal bar.
    local height = glass.barHeight(ctx, 32)
    return math.clamp(math.round(13 * height / 32), 12, 15)
end

-- Elevated capsule surface when the bar itself is non-transparent
-- (transparentBackground = false): luminous frosted white glass in Light Mode
-- and subtle white vibrancy in Dark Mode, matching macOS 27's glass cards.
-- NSGlassEffectView draws its own specular rim, so no manual border is added.
local BAR_CAPSULE_FILL = table.freeze({ light = "#FFFFFF4A", dark = "foreground/0.055" })

-- The rim of a capsule resting over the wallpaper. The macOS 27 UI Kit's glass
-- toolbar buttons carry a 0.5 pt light rim (#A6A6A6 in Dark Mode, #DBDBDB in
-- Light); without one a capsule's edge melts into a dark wallpaper. Light
-- Mode takes a dark hairline instead, which holds over bright wallpaper.
local DOCKED_RIM = table.freeze({ light = "#0000001F", dark = "#FFFFFF38" })
-- At 1x a one-pixel rim is twice as thick as on Retina, so it takes three
-- quarters of the strength to look as quiet.
local DOCKED_RIM_1X = table.freeze({ light = "#00000017", dark = "#FFFFFF2A" })

-- ctx: the widget's context, for the appearance and bar thickness; without one
-- the glass takes the Dark Mode tint and the 48 pt capsule radius.
function glass.props(items: any, ctx: Context?)
    local opaqueBar = ctx ~= nil and ctx.select("bar", "style", "transparent") == false
    local floating = glass.overWindow(ctx)
    items.material = if floating then "ultraThick" else "glass"
    items.fill = if opaqueBar
        then tint(ctx, BAR_CAPSULE_FILL)
        elseif floating then tint(ctx, OVER_WINDOW_TINT)
        else tint(ctx, TINT)
    if floating then
        items.blurRadius = 24
        items.border = tint(ctx, OVER_WINDOW_RIM)
        items.borderWidth = glass.hairlineFor(ctx)
        items.shadow = tint(ctx, OVER_WINDOW_SHADOW)
        items.shadowRadius = if glass.isLight(ctx) then 10 else 12
        items.shadowOffset = OVER_WINDOW_SHADOW_OFFSET
    elseif not opaqueBar then
        items.border = tint(ctx, if glass.displayScale(ctx) < 2 then DOCKED_RIM_1X else DOCKED_RIM)
        items.borderWidth = glass.hairlineFor(ctx)
    end
    -- True macOS 27 capsule corner radius: half its outer thickness (21 pt
    -- on a 48 pt bar; 19 on 44 pt; 17 on 40 pt; 16 on 36 pt; 14 on 32 pt).
    items.radius = (glass.pillWidth(ctx) + glass.capsulePad(ctx) * 2) / 2
    items.pad = glass.capsulePad(ctx)
    return items
end

-- Hover and press, from the macOS 27 UI Kit, which gives glass toolbar
-- buttons no hover state at all: the hover is the kit's selected toolbar
-- button (white 8% plus-lighter in Dark Mode, black 7% in Light), and the
-- press sits between that and the menu bar's pressed item (white 20%,
-- black 8%).
glass.HOVER = "foreground/0.08"
glass.PRESS_FILL = "foreground/0.15"
glass.SEL_SYMBOL = "accentForeground"

-- The vertical bar's selection lens and its symbol, focus pill and counts.
function glass.sidebarSelectionFill(ctx: Context?, away: boolean?): string
    if glass.overWindow(ctx) then
        return tint(ctx, if away then OVER_WINDOW_SIDEBAR_AWAY_TINT else OVER_WINDOW_SIDEBAR_TINT)
    end
    return tint(ctx, if away then SIDEBAR_AWAY_TINT else SIDEBAR_TINT)
end

function glass.sidebarSelectionRim(ctx: Context?, away: boolean?): string
    if glass.overWindow(ctx) then
        return tint(ctx, if away then OVER_WINDOW_SIDEBAR_AWAY_RIM else OVER_WINDOW_SIDEBAR_RIM)
    end
    return tint(ctx, if away then SIDEBAR_AWAY_RIM else SIDEBAR_RIM)
end

function glass.sidebarActiveSymbol(ctx: Context?): string
    return tint(ctx, SIDEBAR_ACTIVE_SYMBOL)
end

-- The active symbol's layers, bottom first. The system blue alone is under
-- the 3:1 a glyph needs on the lens: ~2.5:1 in Dark Mode, ~1.6:1 in Light.
-- The accent over a foreground copy moves any accent toward white in Dark
-- Mode (#479FFF for blue, ~3.7:1), as macOS does, and toward black in Light
-- (~3.2:1).
local ACTIVE_SYMBOL_OVER = table.freeze({ light = "accent/0.55", dark = "accent/0.72" })
function glass.activeSymbolLayers(ctx: Context?): { string }
    return { "foreground", tint(ctx, ACTIVE_SYMBOL_OVER) }
end

-- Appearance-aware accent lens fill: stronger in Light Mode so white symbols
-- keep crisp contrast over light glass, glassier in Dark Mode.
function glass.selectionFill(ctx: Context?): string
    return tint(ctx, SELECTION_TINT)
end

-- A soft shadow under large text on dark glass.
glass.TEXT_SHADOW = "shadow/0.25"
-- The soft shadow that lifts a badge or dot off what it sits on (app badges,
-- unread dots, count capsules), and its blur.
glass.BADGE_SHADOW, glass.BADGE_SHADOW_RADIUS = glass.TEXT_SHADOW, 2

-- A red badge dot `size` across, lifted with the badge shadow. `props` adds
-- its placement (align, dx, dy), key and motion. Light Mode drops the
-- shadow, which reads as a dingy halo on light glass.
function glass.badgeDot(size: number, props: { [any]: any }?, ctx: Context?)
    local dot: { [any]: any } = props or {}
    dot.w, dot.h, dot.radius = size, size, size / 2
    dot.fill = "badge"
    if not glass.isLight(ctx) then
        dot.shadow = glass.BADGE_SHADOW
        dot.shadowRadius = glass.BADGE_SHADOW_RADIUS
    end
    return ui.box(dot)
end
glass.TEXT_LIFT = table.freeze({ x = 0, y = 1 })

-- The hover and press fills of a control resting on `fill` ("role/alpha" or
-- a bare role), or nil for a fill this can't read. OmniWM's hover replaces the
-- fill, so a fixed hover reads strong on a clear row and vanishes on a card:
-- a translucent fill deepens by RAISE for hover and twice that for press,
-- and a solid one (alpha 0.5 and up) eases to SOLID_HOVER and SOLID_PRESS of
-- its alpha, so every filled control answers the pointer alike.
local RAISE = 0.06
local SOLID_HOVER, SOLID_PRESS = 0.86, 0.74
function glass.raise(fill: any): (string?, string?)
    if type(fill) ~= "string" then
        return nil, nil
    end
    local role, alpha = string.match(fill, "^(%a+)/([%d%.]+)$")
    if role == nil and string.match(fill, "^%a+$") then
        role, alpha = fill, "1"
    end
    local parsed = tonumber(alpha)
    if role == nil or parsed == nil then
        return nil, nil
    end
    local a = parsed :: number
    local hover: number = if a >= 0.5 then a * SOLID_HOVER else a + RAISE
    local press: number = if a >= 0.5 then a * SOLID_PRESS else a + 2 * RAISE
    local name = tostring(role)
    return string.format("%s/%.2f", name, hover), string.format("%s/%.2f", name, press)
end

-- Sets props.hover and props.pressFill from props.fill (glass.raise) and
-- returns props.
function glass.raised(props: any): any
    props.hover, props.pressFill = glass.raise(props.fill)
    return props
end

-- How far a clickable panel row reaches into the panel's margin on each
-- side: its padding then puts its content on the panel's text edge, and every
-- row's highlight starts at the same inset (list, agenda, reminder, lyric and
-- footer rows).
glass.ROW_BLEED = 3

-- Widens a row (its props, `pad` included) by glass.ROW_BLEED on each side of
-- `width` and returns it in a stack `width` wide. appear and exit move to
-- the stack, the node that enters and leaves; the row keeps its key.
function glass.bleed(props: any, width: number): any
    local bleed = glass.ROW_BLEED
    local key, appear, exit = props.key, props.appear, props.exit
    props.appear, props.exit = nil, nil
    props.w = width + 2 * bleed
    -- OmniWM offsets (dx) only a stack's children.
    props.align, props.dx = "leading", -bleed
    return ui.stack {
        key = if key then key .. ":bleed" else nil,
        appear = appear,
        exit = exit,
        w = width,
        h = props.h,
        ui.row(props),
    }
end

-- Adds press and smooth hover motion to a button's props. The standard hover
-- on a filled control steps up from its fill (glass.raise); on a clear one it
-- is glass.HOVER, deepening to glass.PRESS_FILL while pressed, like macOS 27
-- controls.
function glass.pressable(props: any, scale: number?): any
    props.pressScale = scale or glass.PRESS
    props.pressAnimate = glass.SPRING
    props.animate = props.animate or glass.GENTLE
    props.hoverAnimate = props.hoverAnimate or "smooth"
    if props.hover == glass.HOVER then
        local hover, press = glass.raise(props.fill)
        props.hover = hover or glass.HOVER
        props.pressFill = props.pressFill or press or glass.PRESS_FILL
    end
    return props
end

-- Cohesive popover enter transition anchored to the bar's edge: one unified
-- Liquid Glass sheet scaling crisply from the anchor side without child stagger.
function glass.panelEnter(ctx: Context?): Enter
    local edge = barEdge(ctx)
    if edge == "right" then
        return { opacity = 0, scale = 0.96, dx = 6, curve = "fastSpatial" }
    elseif edge == "bottom" then
        return { opacity = 0, scale = 0.96, dy = 6, curve = "fastSpatial" }
    elseif edge == "top" then
        return { opacity = 0, scale = 0.96, dy = -6, curve = "fastSpatial" }
    end
    return { opacity = 0, scale = 0.96, dx = -6, curve = "fastSpatial" }
end

-- SF Symbols Bounce-style one-shot pulse for discrete state toggles (Night
-- Shift, AirPods noise control, play/pause); never used on frequent nav.
-- OmniWM pulse keyframes are additive deltas that return to 0 at rest.
function glass.bounce(key: string | number): Pulse
    return { key = key, duration = 0.26, scale = { 0, 0.16, -0.03, 0 } }
end

-- Asymmetric mute/unmute pulse: muting gives a brief damped recoil and subtle
-- head-shake (silencing), while unmuting blooms outward crisply.
function glass.mutePulse(muted: boolean, prefix: string?): Pulse
    local tag = (prefix or "mute") .. (if muted then ":muted" else ":on")
    if muted then
        return { key = tag, duration = 0.28, scale = { 0, -0.08, 0.02, 0 }, rotate = { 0, -5, 4, -1.5, 0 } }
    end
    return { key = tag, duration = 0.24, scale = { 0, 0.14, -0.02, 0 } }
end

-- Tiles inside a pill that come and go (alerts, media, AirPods modes, mic)
-- grow in from slightly smaller and fade, and leave the same way, instead of
-- popping.
local PRESENCE_APPEAR = table.freeze({ opacity = 0, scale = 0.85, animate = glass.SPRING })
local PRESENCE_EXIT = table.freeze({ opacity = 0, scale = 0.85, animate = glass.GENTLE })
function glass.presence(props: any): any
    props.appear = PRESENCE_APPEAR
    props.exit = PRESENCE_EXIT
    return props
end

-- Top-level glass capsules glide in from and back toward the screen edge
-- (left, right, top or bottom), like the macOS Dock, when the bar mounts or
-- a capsule comes and goes. Built once per edge: every capsule takes them on
-- every render.
local function horizontalEdgeMotion(sign: number)
    local anchor = table.freeze({ x = if sign > 0 then 1 else 0, y = 0.5 })
    return table.freeze({
        appear = table.freeze({ opacity = 0, scale = 0.94, dx = sign * 14, anchor = anchor, animate = glass.SPRING }),
        exit = table.freeze({ opacity = 0, scale = 0.94, dx = sign * 10, anchor = anchor, animate = glass.GENTLE }),
    })
end

local function verticalEdgeMotion(sign: number)
    local anchor = table.freeze({ x = 0.5, y = if sign > 0 then 1 else 0 })
    return table.freeze({
        appear = table.freeze({ opacity = 0, scale = 0.94, dy = sign * 10, anchor = anchor, animate = glass.SPRING }),
        exit = table.freeze({ opacity = 0, scale = 0.94, dy = sign * 8, anchor = anchor, animate = glass.GENTLE }),
    })
end

local CAPSULE_LEFT, CAPSULE_RIGHT = horizontalEdgeMotion(-1), horizontalEdgeMotion(1)
local CAPSULE_TOP, CAPSULE_BOTTOM = verticalEdgeMotion(-1), verticalEdgeMotion(1)

function glass.capsulePresence(props: any, ctx: Context?)
    local edge = barEdge(ctx)
    local motion = if edge == "right"
        then CAPSULE_RIGHT
        elseif edge == "bottom" then CAPSULE_BOTTOM
        elseif edge == "top" then CAPSULE_TOP
        else CAPSULE_LEFT
    props.appear = motion.appear
    props.exit = motion.exit
    return props
end

-- Container shared by the workspaces and scratchpads: one glass capsule, with
-- a steadier tint than the smaller capsules (COLUMN_TINT above) when floating.
function glass.panel(items: any, ctx: Context?, horizontal: boolean?)
    items.pad = 0
    glass.props(items, ctx)
    if ctx == nil or ctx.select("bar", "style", "transparent") ~= false then
        items.fill = tint(ctx, if glass.overWindow(ctx) then OVER_WINDOW_TINT else COLUMN_TINT)
    end
    local wrapped = glass.capsulePresence(items, ctx)
    return if horizontal then ui.row(wrapped) else ui.column(wrapped)
end

-- Group look shared by workspaces and scratchpads: the vertical bar's
-- luminous frosted glass lens when active (quieter on a display without
-- keyboard focus), bare otherwise. Clears any default occupiedBackground fill
-- set by OmniWM's workspaces widget so inactive groups sit cleanly on the
-- shared capsule instead of stacking into separate oval pills.
function glass.paintGroup(node: any, active: boolean, away: boolean?, ctx: Context?)
    node.radius = glass.tileRadiusFor(ctx)
    if active then
        node.fill = glass.sidebarSelectionFill(ctx, away)
        node.border = glass.sidebarSelectionRim(ctx, away)
        node.borderWidth = glass.hairlineFor(ctx)
    else
        node.fill = nil
        node.border = nil
        node.borderWidth = nil
    end
    node.hover = if active then nil else glass.HOVER
    -- The selection glides between workspaces; a click dips the group.
    glass.pressable(node, glass.PRESS_BUTTON)
end

-- What moves on a track (a slider's or switch's knob, today's temperature):
-- white in both appearances.
glass.THUMB = "#FFFFFFFF"

-- The empty part of a track over glass (sliders, switches, progress bars),
-- from the macOS 27 UI Kit's "Over-glass" controls: white 4% + 3%
-- (plus-lighter) in Dark Mode, black 20% + 7% in Light. Plain foreground at a
-- little more stands in for the plus-lighter blend.
function glass.emptyTrack(ctx: Context?): string
    return if glass.isLight(ctx) then "foreground/0.24" else "foreground/0.16"
end

-- The width of `text` in the system font at `size` and `weight`. Shared
-- with the command palette (palette.luau).
function glass.textWidth(ctx: Context, text: string, size: number, weight: Weight): number
    return math.ceil((ctx.format.measure(text, { size = size, weight = weight })))
end

-- Height of a one-symbol tile in the bottom pills (see widgets/controls).
function glass.tileHeight(w: number): number
    return math.round(w * 0.8)
end

-- Caption under a bar tile's symbol: 10 pt at every bar size, the kit's
-- Mini label and the floor for words and numerals (9 pt is only for
-- chevrons and modifier glyphs).
glass.CAPTION_SIZE = 10
-- Its ink on a vertical bar (counts, the weekday): firmer than
-- secondaryForeground, which faded over warm light glass, and firm enough
-- for 4.5:1 on a capsule over a white wallpaper.
glass.CAPTION_COLOR = "foreground/0.82"

-- The finished look (lib/look.luau), for the parts look.luau requires,
-- which cannot require it back. look.luau hands it over with bindLook once
-- skin() has built it; reading it before then is an error.
local boundLook: any = nil
glass.look = setmetatable({}, {
    __index = function(_, key)
        assert(boundLook, "glass.look: lib/look.luau has not been built yet")
        return boundLook[key]
    end,
}) :: any

function glass.bindLook(look: any)
    boundLook = look
end

return table.freeze(glass)
