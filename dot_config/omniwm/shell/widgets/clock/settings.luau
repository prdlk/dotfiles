-- The clock's options: Mullion's (shell/mullion/widgets/clock/settings.luau),
-- which its calendar panel reads; init.luau uses `date`.
return {
    options = {
        date = {
            type = "boolean",
            title = "Show date",
            default = true,
        },
        agendaEvents = {
            type = "number",
            title = "Upcoming events shown",
            default = 6,
            min = 1,
            max = 12,
            step = 1,
        },
        reminders = {
            type = "number",
            title = "Reminders shown (0: off)",
            default = 2,
            min = 0,
            max = 10,
            step = 1,
        },
    },
}
