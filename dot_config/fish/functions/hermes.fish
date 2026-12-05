function hermes --description "Proxy hermes CLI to goliath; keep desktop local"
    if test (count $argv) -gt 0; and contains -- $argv[1] desktop gui
        env HERMES_DESKTOP_REMOTE_URL="https://goliath.tail62ced9.ts.net" command hermes $argv
        return $status
    end

    set -l remote_cmd 'export PATH="$HOME/.local/bin:$PATH"; hermes'
    if test (count $argv) -gt 0
        set remote_cmd "$remote_cmd "(string escape -- $argv | string join ' ')
    end

    ssh -t goliath $remote_cmd
end
