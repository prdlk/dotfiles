-- Mullion's workspace labels (overrides the style's lib/mullion/workspaces.luau):
-- an SF Symbol per workspace instead of its number, by what init.luau's rules
-- put there. The hint is the slot key (Mod+N), shown in keyboard modes.
return {
    ["1"] = { symbol = "sparkles", hint = "1", shortcut = "Left Option+1" }, -- agents: Hermes, Orca
    ["2"] = { symbol = "terminal", hint = "2", shortcut = "Left Option+2" }, -- browsers and terminals
    ["3"] = { symbol = "rectangle.split.2x1", hint = "3", shortcut = "Left Option+3" }, -- half-width columns
    ["4"] = { symbol = "scribble.variable", hint = "4", shortcut = "Left Option+4" }, -- Excalidraw
    ["5"] = { symbol = "circle", hint = "5", shortcut = "Left Option+5" },
    ["6"] = { symbol = "triangle", hint = "6", shortcut = "Left Option+6" },
    ["7"] = { symbol = "square", hint = "7", shortcut = "Left Option+7" },
    ["8"] = { symbol = "display", hint = "8", shortcut = "Left Option+8" }, -- second display
    ["9"] = { symbol = "display.2", hint = "9", shortcut = "Left Option+9" },
}
