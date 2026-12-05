# ghn <org>/<repo>: complete "<org>/" from prad.codes (Gitea) and github.com orgs.
# The org list costs two network round trips, so it is fetched once per shell.
function __ghn_orgs
    if not set -q __ghn_orgs_cache
        set -l orgs (command ghn --orgs 2>/dev/null)
        test (count $orgs) -gt 0; or return
        set -g __ghn_orgs_cache $orgs
    end
    string replace -r '^([^\t]+)' '$1/' -- $__ghn_orgs_cache
end

complete -c ghn -f
complete -c ghn -n __fish_is_first_arg -a '(__ghn_orgs)'
