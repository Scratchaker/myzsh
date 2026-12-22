# fzf config
command -v fzf >/dev/null 2>&1 && eval "$(fzf --zsh)"

# zoxide config
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh --cmd cd)"
    [ "$(pwd)" != "$HOME" ] && __zoxide_hook # Make zoxide add directory to database when directly opening terminal to it
fi

# Homebrew config
for brew_bin in "$HOME/.linuxbrew/bin/brew" "/home/linuxbrew/.linuxbrew/bin/brew" "/usr/local/bin/brew" "/opt/homebrew/bin/brew"; do
    if [ -x "$brew_bin" ]; then
        eval "$("$brew_bin" shellenv)"
        break
    fi
done
unset brew_bin

# Prompt for installation when no packcage found
# Debian/Ubuntu (apt)
[[ -f /etc/zsh_command_not_found ]] && . /etc/zsh_command_not_found
# Arch Linux (pacman)
[[ -f /usr/share/doc/pkgfile/command-not-found.zsh ]] && . /usr/share/doc/pkgfile/command-not-found.zsh
# Fedora (PackageKit)
[[ -f /etc/profile.d/PackageKit.sh ]] && . /etc/profile.d/PackageKit.sh
