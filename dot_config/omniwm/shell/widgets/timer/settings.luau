-- Options for the timer widget (init.luau), edited under Settings > Styles &
-- Widgets > Bar or in shell.luau as profiles.<profile>.widgets.timer.
return {
    options = {
        presets = {
            type = "string",
            title = "Preset durations (minutes, comma-separated)",
            default = "5, 15, 25, 50",
            maxLength = 64,
        },
        label = {
            type = "string",
            title = "Label",
            default = "Timer",
            maxLength = 32,
        },
        step = {
            type = "number",
            title = "Minutes added by + and right-click",
            default = 5,
            min = 1,
            max = 60,
            step = 1,
        },
    },
}
