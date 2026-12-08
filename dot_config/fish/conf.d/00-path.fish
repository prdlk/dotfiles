# PATH — runs for every shell (scripts need these too).
# ~/.local/bin comes first here: mise.run installs mise there (Ubuntu), and
# 40-tools.fish needs it.
# ~/.cargo/bin is handled by rustup.fish.
fish_add_path $HOME/.local/bin

# Homebrew: macOS (Apple silicon, Intel), then Linux (Linuxbrew). Formulae
# and casks from .chezmoidata/packages.yaml on macOS.
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    if test -x $brew
        $brew shellenv fish | source
        break
    end
end

fish_add_path $HOME/.bun/bin
fish_add_path $HOME/.cache/.bun/bin
fish_add_path $HOME/.local/share/go/bin

# atuin from its own installer (setup.atuin.sh), when present; atuin's init in
# config.fish runs after this.
test -d $HOME/.atuin/bin; and fish_add_path $HOME/.atuin/bin

# Android SDK under ~/.local/share/android-sdk. Prepended so they win over the
# legacy AUR android-sdk tools (/opt/android-sdk/tools) a login PATH may carry.
fish_add_path $HOME/.local/share/android-sdk/platform-tools
fish_add_path $HOME/.local/share/android-sdk/cmdline-tools/latest/bin
fish_add_path $HOME/.local/share/android-sdk/emulator

# pnpm
set -gx PNPM_HOME $HOME/.local/share/pnpm
fish_add_path $PNPM_HOME/bin
