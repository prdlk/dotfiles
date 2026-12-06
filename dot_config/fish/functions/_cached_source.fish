# Source the fish script a tool prints for shell init (`starship init fish`,
# `zoxide init fish`, …) from a cache file instead of running the tool in
# every shell. The cache is rebuilt when the command line, the binary (path or
# mtime), an --exclude pattern or one of the --depends files (path or mtime)
# changes; its first line records that key. --exclude drops the output lines
# matching a regex (parts that depend on the environment it ran in).
#
# Usage: _cached_source [-d FILE]... [-x REGEX]... -- COMMAND [ARGS...]
# Returns 1 when COMMAND is not installed or prints nothing.
function _cached_source --description 'Source a tool init script, cached'
    argparse 'd/depends=+' 'x/exclude=+' -- $argv; or return
    set -l bin (command -s -- $argv[1]); or return 1

    set -l key "# $argv | $bin "(path mtime -- $bin)
    set -q _flag_exclude[1]; and set key "$key | -x $_flag_exclude"
    for dep in $_flag_depends
        # A missing file has no mtime: quoted, so the key keeps its other parts.
        set key "$key | $dep $(path mtime -- $dep)"
    end

    set -l dir $XDG_CACHE_HOME
    test -n "$dir"; or set dir $HOME/.cache
    set -l file $dir/fish/init/(string join -- _ $argv | string escape --style=var).fish

    set -l header
    test -r $file; and read header <$file
    if test "$header" != "$key"
        set -l out ($bin $argv[2..] 2>/dev/null | string collect -N)
        if set -q _flag_exclude[1]
            set out (string split \n -- $out | string match -rv -- (string join '|' -- $_flag_exclude) | string collect -N)
        end
        test -n "$out"; or return 1
        if not begin
                command mkdir -p $dir/fish/init
                and printf '%s\n%s' $key $out >$file.$fish_pid
                and command mv -f $file.$fish_pid $file
            end
            # Unwritable cache: use the output this once.
            command rm -f $file.$fish_pid
            printf '%s' $out | source
            return
        end
    end
    source $file
end
