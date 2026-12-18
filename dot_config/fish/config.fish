# Config is split into autoloaded files (see `man fish` → Configuration files):
#   conf.d/00-path.fish          PATH entries
#   conf.d/10-env.fish           environment + fish_greeting + fzf theme
#   conf.d/20-aliases.fish       aliases (rendered from .chezmoidata/aliases.yaml)
#   conf.d/40-tools.fish         mise / fzf / zoxide init
#   conf.d/50-terminal-title.fish tmux window title
#   conf.d/secrets.fish          API keys (age-encrypted in the dotfiles)
#   functions/                   one autoloaded function per file
#   functions/fish_user_key_bindings.fish  key bindings
#
# Only the prompt and history init live here. Startup budget: every external
# command run here costs every new shell a few ms, so tool init scripts are
# cached (functions/_cached_source.fish) and functions are autoloaded.
status is-interactive; or return

# Vi mode. Set before the first prompt so fish loads the vi bindings once,
# then fish_user_key_bindings on top.
set -g fish_key_bindings fish_vi_key_bindings

function starship_transient_prompt_func
    starship module character
end

function starship_transient_rprompt_func
    starship module time
end

# Over ssh the prompt takes this host's accent (~/.config/starship-ssh.toml).
set -q SSH_CONNECTION; and set -gx STARSHIP_CONFIG ~/.config/starship-ssh.toml
_cached_source -- starship init fish --print-full-init
enable_transience

# Pin the prompt to the bottom of the terminal (FISH_BOTTOM_PROMPT=1; the
# default from conf.d/10-env.fish is 0, the normal top prompt).
# functions/clear.fish and the ctrl-l binding re-pin it after clearing.
test "$FISH_BOTTOM_PROMPT" = 1; and printf '\e[%d;1H' $LINES

# atuin's init gives each shell (level) a session id from `atuin uuid`; set it
# here first, under the same condition, without running atuin.
if not set -q ATUIN_SESSION; or test "$ATUIN_SHLVL" != "$SHLVL"
    set -gx ATUIN_SESSION (_atuin_uuid)
    set -gx ATUIN_SHLVL $SHLVL
end
_cached_source -d ~/.atuin/config.toml -- atuin init fish

# atuin 18.21 dropped `atuin ai init`; the `?` binding it used to emit is
# functions/_atuin_ai_question_mark.fish.
bind "?" _atuin_ai_question_mark

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :
