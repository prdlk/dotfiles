-- An invisible 1 pt slot between two bar tiles. OmniShell spaces a lane's
-- widgets a fixed 8 pt apart and gives no setting for it; a slot of its own
-- takes that gap on each side, so a spacer between two tiles turns 8 pt into
-- 17 pt. A zero-size slot takes no room (and no gaps), so this is 1 pt.
function render(ctx)
    return ui.box{ w = 1, h = 1 }
end
