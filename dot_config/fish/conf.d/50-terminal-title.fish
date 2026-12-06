# Set the tmux/screen window name from $PWD (the ESC-k sequence).
# fish_title() handles the regular terminal title; this targets multiplexers,
# so shells outside one skip it.
status is-interactive; or return
set -q TMUX; or set -q STY; or return

function terminal_title --on-variable PWD
    printf '\033k%s\033\\' (prompt_pwd)
end
terminal_title
