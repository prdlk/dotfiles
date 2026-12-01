function yays --description 'yay -S: sudo password up front, no clean/diff/edit menus, no prompts'
    if test (count $argv) -eq 0
        echo "usage: yays <pkg>..." >&2
        return 2
    end

    # Password first, then nothing to answer: the clean-build, diff and
    # PKGBUILD-edit menus get "None", --noconfirm takes pacman's default for
    # the rest (proceed: yes; conflicting-package removal: no, which aborts
    # rather than removes), and --sudoloop keeps sudo alive through long
    # AUR builds so it never asks again.
    sudo -v
    or return

    yay -S --answerclean None --answerdiff None --answeredit None --noconfirm --sudoloop $argv
end
