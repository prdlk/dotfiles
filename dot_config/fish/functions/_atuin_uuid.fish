# A session id like `atuin uuid` prints (UUIDv7, simple form), made without
# running atuin. atuin reads the session's start time from the v7 timestamp:
# here the shell's own start, from /proc (btime + starttime in 10 ms ticks).
# Without /proc (macOS) it asks atuin.
function _atuin_uuid
    set -l btime
    test -r /proc/stat; and set btime (string match -rg '^btime (\d+)$' </proc/stat)
    set -l stat
    if test -n "$btime"; and read stat </proc/self/stat
        # Fields after "pid (comm) ": state is field 3, starttime field 22.
        set -l fields (string split ' ' -- (string replace -r '^.*\) ' '' -- $stat))
        set -l ms (math --scale 0 "$btime * 1000 + $fields[20] * 10")
        printf '%012x7%03x%x%03x%012x\n' $ms (random 0 4095) (random 8 11) (random 0 4095) (random 0 281474976710655)
    else
        command atuin uuid
    end
end
