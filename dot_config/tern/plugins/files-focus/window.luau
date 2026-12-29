-- Opening a file from the Files pane (Enter, double-click, the row menu)
-- leaves the keyboard in the tree. Let Tern's own open run (it also turns a
-- showing glimpse into the block), then hand the keyboard to the file block,
-- so typing goes straight into the editor.
--
-- A single click's glimpse (how "glimpse") passes through untouched: the card
-- keeps the tree's focus, so ↑/↓ still step through files.
--
-- cx.layout:focus() only moves the tab's focused pane; the Files tree keeps
-- the keys. `focus_files` (Focus Files, ctrl+0) pressed while the tree has
-- them sends them back to the focused block, which the open makes the file
-- block. It is a toggle, so it runs once, after the open and the gesture have
-- settled: a double-click's mouse-up hands the keys back to the tree.

local SETTLE_MS = 120

local pending = nil

tern.route.open(function(req, _cx)
	if req.origin ~= "files" or req.how == "glimpse" then
		return nil
	end
	if pending ~= nil then
		pending:cancel()
	end
	pending = tern.timer(SETTLE_MS, function(tcx)
		pending = nil
		if tcx ~= nil then
			tcx:action("focus_files")
		end
	end)
	return nil
end)
