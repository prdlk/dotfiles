#!/usr/bin/env bash
# A tmux window's name, `<icon> <program>` (automatic-rename-format in
# tmux.conf). The program is #{pane_current_command} without a login shell's
# leading "-". Under atuin's pty-proxy (pty_proxy.enabled, for output
# capture) the shell runs on a pty of the proxy's own, so tmux finds `atuin`
# in the foreground of every pane. Then the program is the one in the
# foreground of the proxy's pty: the process group the proxy's child (the
# shell) has the terminal for, named the way tmux names one (first word of its
# command line, basename). The icon is tmux-nerd-font-window-name's for that
# program (tmux-nerd-font-window-name.yml).
#
# tmux shows a #() job's output one rename cycle late, so a window whose name
# is stale gets it set directly, with automatic-rename turned back on (the
# plugin's own fix).
#
# Usage: window-name.sh <pane_current_command> <pane_pid> <window_panes> <window_id>

name=$1 pane_pid=$2 panes=$3 window=$4

if [ "$name" = atuin ]; then
	program=$(ps -Ao pid=,ppid=,tpgid=,args= | awk -v pane="$pane_pid" '
		{ cmd[$1] = $4 }
		$2 == pane && fg == "" { fg = $3 }
		END { if (fg in cmd) print cmd[fg] }')
	[ -n "$program" ] && name=${program##*/}
fi
name=${name#-}

icon=$("$HOME/.config/tmux/plugins/tmux-nerd-font-window-name/bin/tmux-nerd-font-window-name" "$name" "$panes" "$pane_pid" 2>/dev/null)
label="${icon:+$icon }$name"

if [ -n "$window" ] && [ "$(tmux display-message -p -t "$window" '#{window_name}')" != "$label" ]; then
	{ tmux rename-window -t "$window" "$label" && tmux set-option -w -t "$window" automatic-rename on; } >/dev/null 2>&1 &
fi
printf '%s\n' "$label"
