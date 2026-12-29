# Define startup script
RUN_FASTFETCH=1
if [ -n "$SSH_TTY" ]; then
    # SSH Session
    RUN_FASTFETCH=0
fi
case "$(basename "$(ps -o comm= -p $PPID 2>/dev/null)")" in
    guake|yakuake|dolphin|kate|vscode|code|codium|zsh)
        # Running inside an application where fastfetch should not appear (You may need to add more)
        RUN_FASTFETCH=0
        ;;
esac

# Terminal window too small
if [ "$(tput cols)" -lt 142 ] || [ "$(tput lines)" -lt 26 ]; then
    RUN_FASTFETCH=0
fi

# Make dolphin terminal clear after changing directory
case "$(basename "$(ps -o comm= -p $PPID 2>/dev/null)")" in
    dolphin)
        cd() {
            builtin cd ${1:-$HOME}
            clear
        }
        ;;
esac


if [ "$RUN_FASTFETCH" -eq 1 ]; then
	if command -v fastfetch >/dev/null 2>&1; then
        fastfetch
    fi
fi

# Use a separate history file per distrobox container
if [[ -n "$CONTAINER_ID" ]]; then
    export HISTFILE="$HOME/.zsh_history_${CONTAINER_ID}"
fi
# Use a separate history file in some applications (You may need to add more)
case "$(basename "$(ps -o comm= -p $PPID 2>/dev/null)")" in
    dolphin|kate|vscode|code|codium)
        HISTFILE="$HOME/.zsh_history_$(basename "$(ps -o comm= -p $PPID 2>/dev/null)")"
        ;;
esac
