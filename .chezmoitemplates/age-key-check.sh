# sh -c script: prints "yes" when the age identity file $1 is the identity of
# the recipient $2 ($0 is the chezmoi binary), else nothing; always exits 0.
# Proof by round trip: "ok" encrypted to $2 must decrypt with $1. chezmoi has
# no identity flag (and 2.75 dropped `age-keygen -y`), so a throwaway config
# holds both, with its own state file: no lock on the real one, which a
# running init or apply holds.
[ -f "$1" ] || exit 0
dir=$(mktemp -d "${TMPDIR:-/tmp}/chezmoi-age.XXXXXX") || exit 0
trap 'rm -rf "$dir"' EXIT
printf 'encryption = "age"\n[age]\n    identity = '\''%s'\''\n    recipient = '\''%s'\''\n    useBuiltin = true\n' "$1" "$2" >"$dir/chezmoi.toml"
set -- "$0" --config "$dir/chezmoi.toml" --persistent-state "$dir/state.boltdb" --no-tty
out=$(printf ok | "$@" encrypt 2>/dev/null | "$@" decrypt 2>/dev/null)
[ "$out" = ok ] && echo yes
exit 0
