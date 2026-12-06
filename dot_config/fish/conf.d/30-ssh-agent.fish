# ssh-agent for interactive shells. Scripts inherit whatever agent they get.
status is-interactive; or return

if not set -q SSH_AUTH_SOCK
    # Start or reuse a single ssh-agent shared across shells. An agent from
    # outside (systemd unit, forwarding, keyring) skips all this.
    set -l env_file $HOME/.ssh/agent.env.fish
    test -r $env_file; and source $env_file

    # Is the recorded agent alive? Where /proc exists, its socket and process
    # answer without running anything; elsewhere ssh-add -l (2 = no agent).
    set -l comm
    if test -S "$SSH_AUTH_SOCK"; and test -d /proc/self
        test -n "$SSH_AGENT_PID"; and read comm </proc/$SSH_AGENT_PID/comm 2>/dev/null
    else if test -S "$SSH_AUTH_SOCK"
        ssh-add -l >/dev/null 2>&1
        test $status -ne 2; and set comm ssh-agent
    end
    if test "$comm" != ssh-agent
        ssh-agent -c | string replace -r '^setenv (\S+) (\S+);$' 'set -gx $1 $2' | string match -rv '^echo ' >$env_file
        source $env_file
    end
end

# Load ~/.ssh/id_ed25519 (no passphrase) when the agent holds no identities
# yet (ssh-add -l exit 1), so git, ssh and forwarding have it from the first
# prompt. In the background: the prompt does not wait for ssh-add.
# ~/.ssh/config's AddKeysToAgent covers the key's first use anyway.
if set -q SSH_AUTH_SOCK; and test -r ~/.ssh/id_ed25519
    command sh -c 'ssh-add -l >/dev/null 2>&1; [ $? -ne 1 ] || exec ssh-add -q "$1" </dev/null' sh ~/.ssh/id_ed25519 >/dev/null 2>&1 &
    disown $last_pid 2>/dev/null
end
