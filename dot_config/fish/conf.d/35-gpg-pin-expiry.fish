# YubiKey PIN expiry. gpg-agent caches a card PIN with no time limit and the
# card stays verified until it is reset, so gpg-agent.conf's 12 h cache TTL
# does not cover it. When an interactive shell starts 12 h or more after the
# last flush, flush the agent's cache and stop scdaemon (it restarts on
# demand); the next decryption asks for the PIN again. A reboot clears both
# anyway. Two builtins per shell start; gpgconf runs only at a flush.
status is-interactive; or return
type -q gpgconf; or return

set -l stamp $HOME/.local/state/gnupg/pin-flush
if not test -e $stamp
    mkdir -p (path dirname $stamp)
    touch $stamp
else if test (path mtime --relative $stamp) -ge 43200
    touch $stamp
    gpgconf --reload gpg-agent 2>/dev/null
    gpgconf --kill scdaemon 2>/dev/null
end
