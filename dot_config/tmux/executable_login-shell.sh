#!/bin/sh
# tmux's default-command (tmux.conf): start the user's login shell, the one
# the system has on record (chsh), as a login shell. tmux.conf sets
# default-shell to /bin/sh for its own commands, and tmux exports that as
# $SHELL in every pane, so neither names the real shell: look it up in the
# user database and export it as $SHELL again.
user=$(id -un)
case $(uname -s) in
Darwin) shell=$(dscl . -read "/Users/$user" UserShell 2>/dev/null | sed 's/^UserShell: //') ;;
*)
    shell=$(getent passwd "$user" 2>/dev/null || grep "^$user:" /etc/passwd)
    shell=${shell##*:}
    ;;
esac
[ -x "$shell" ] || shell=/bin/sh
SHELL=$shell
export SHELL
exec "$shell" -l
