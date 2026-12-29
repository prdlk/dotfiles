-- Vim-style pane keys, the Tern half of tmux.conf's vim-aware ctrl+h/j/k/l.
-- settings.json `keybinds` binds the chords to these commands.
--
-- A terminal whose foreground program handles the keys itself (Vim and
-- Neovim splits, fzf's list, a tmux inside Tern) gets the key's byte;
-- every other pane (omp, shells, Tern's own blocks) moves focus instead.
-- ctrl+w closes the pane, except in a terminal, whose program keeps it as
-- delete-word (shells) or the window prefix (Vim).

local OWN_KEYS = { vi = true, vim = true, nvim = true, fzf = true, tmux = true }

local function focused(cx)
	local id = cx.session:focused()
	if id == nil then
		return nil, nil
	end
	return id, cx.session:pane(id)
end

-- The foreground program Tern names, else the first word of the command the
-- shell runs (a program that never sets a title can stay named after the shell).
local function owns_keys(pane)
	if pane.kind ~= "terminal" then
		return false
	end
	if OWN_KEYS[(pane.program or ""):match("[^/]*$")] then
		return true
	end
	local line = pane.running and pane.running.line or ""
	return OWN_KEYS[(line:match("^%s*(%S+)") or ""):match("[^/]*$")] == true
end

local function move(id, title, dir, byte)
	tern.command({
		id = id,
		title = title,
		icon = "arrow-" .. dir,
		run = function(cx)
			local pane_id, pane = focused(cx)
			if pane_id and pane and owns_keys(pane) then
				cx:run(pane_id, byte)
			else
				cx:action("focus_pane:" .. dir)
			end
		end,
	})
end

move("left", "Focus pane left (vim-aware)", "left", "\x08")
move("down", "Focus pane down (vim-aware)", "down", "\x0a")
move("up", "Focus pane up (vim-aware)", "up", "\x0b")
move("right", "Focus pane right (vim-aware)", "right", "\x0c")

tern.command({
	id = "close",
	title = "Close pane (terminals keep ctrl+w)",
	icon = "x",
	run = function(cx)
		local pane_id, pane = focused(cx)
		if pane_id and pane and pane.kind == "terminal" then
			cx:run(pane_id, "\x17")
		else
			cx:command("close_pane")
		end
	end,
})
