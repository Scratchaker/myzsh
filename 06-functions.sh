# Other functions
__LINUX_ONLY='[ "$(uname -s)" != "Linux" ] && { echo "Incompatible OS, use Linux." >&2; return 1; }'

pyvenv() {
    local venvDir="${1:-venv}"

    if [ ! -d "$venvDir" ]; then
        echo "Creating venv at '$venvDir'..."
        python3 -m venv "$venvDir" || return 1
    fi

    source "$venvDir/bin/activate"
}
detach() {
    (nohup "$@" >/dev/null 2>&1 &)
}
extract() { # From: https://github.com/ChrisTitusTech/mybash
	for archive in "$@"; do
		if [ -f "$archive" ]; then
			case $archive in
			*.tar.bz2) tar xvjf $archive ;;
			*.tar.gz) tar xvzf $archive ;;
			*.bz2) bunzip2 $archive ;;
			*.rar) rar x $archive ;;
			*.gz) gunzip $archive ;;
			*.tar) tar xvf $archive ;;
			*.tbz2) tar xvjf $archive ;;
			*.tgz) tar xvzf $archive ;;
			*.zip) unzip $archive ;;
			*.Z) uncompress $archive ;;
			*.7z) 7z x $archive ;;
			*) echo "Don't know how to extract '$archive'..." >&2
			;;
			esac
		else
			echo "'$archive' is not a valid file!" >&2
		fi
	done
}

autotype() {
  eval "$__LINUX_ONLY"
  if [ $# -eq 0 ]; then
    echo "No argument provided."
    return 1
  fi
  for i in 3 2 1; do
    echo -ne "\rTyping in $i seconds..."
    sleep 1
  done
  echo -e "\rTyping...              "
  xdotool type "$*"
}

en-to-es-kbd() { # Output text to type in an es_ES keyboard to an en_US configured OS
  echo "$*" | python3 -c '
import sys

src = """`1234567890-=qwertyuiop[]\\asdfghjkl;\x27zxcvbnm,./~!@#$%^&*()_+QWERTYUIOP{}|ASDFGHJKL:"ZXCVBNM<>?"""
dst = """º1234567890\x27¡qwertyuiop`+çasdfghjklñ´zxcvbnm,.-ª!"·$%&/()=?¿QWERTYUIOP^*ÇASDFGHJKLÑ¨ZXCVBNM;:_"""

assert len(src) == len(dst), f"{len(src)} != {len(dst)}"
table = str.maketrans(src, dst)
print(sys.stdin.read().translate(table), end="")
'
}

mkcd() {
    mkdir -p "$*"
    cd "$*"
}

# Copy and go to the directory
cpcd() {
	if [ -d "$2" ]; then
		cp "$1" "$2" && cd "$2"
	else
		cp "$1" "$2"
	fi
}

# Move and go to the directory
mvcd() {
	if [ -d "$2" ]; then
		mv "$1" "$2" && cd "$2"
	else
		mv "$1" "$2"
	fi
}

# chpwd
chdirhook() {
    # Activate/deactivate Python virtual environments
    if [[ -n "$VIRTUAL_ENV" ]]; then
      # Deactivate
      if [[ "$PWD" != "${VIRTUAL_ENV:h}"* ]]; then
        deactivate
      fi
    else
      for i in "./.venv/bin/activate" "./venv/bin/activate"; do
        if [ -f "$i" ]; then
          source "$i"
          break
        fi
      done
    fi
    # List directory contents if there are fewer than 30 items
    if [ "$(ls -1 | wc -l)" -lt 30 ]; then
      command -v eza >/dev/null 2>&1 && eza --icons || ls
    fi
}
chpwd_functions+=(chdirhook)

# Temporary container for testing with persistent home.
# DO NOT RUN DANGEROUS COMMANDS IN THE CONTAINER: They can reach the host. The container's purpose is to test stuff without dirtying the host.
test-container(){
  local CONTAINER_HOME="${CONTAINER_HOME:-$(pwd)/.containerhome}"
  local CONTAINER_IMAGE="${CONTAINER_IMAGE:-debian:latest}"
  local CONTAINER_SHELL="${CONTAINER_SHELL:-/bin/bash}"
  local CONTAINER_PKGS="${CONTAINER_PKGS:-nano vim}"

  SHELL="$CONTAINER_SHELL" distrobox-ephemeral --home "$CONTAINER_HOME" --image "$CONTAINER_IMAGE" --additional-packages "$CONTAINER_PKGS" "$@"
}

# Open a packcage's aur website for checkup
aurcheck() {
  xdg-open "https://aur.archlinux.org/packages/$1"
}

# Flatpak management functions
# Find flatpak appid
flatid() {
  eval "$__LINUX_ONLY"
  flatpak list --app --columns=application | tail -n +1 | grep -i "$1" | head -1
}
# Run flatpak
flatrun() {
  eval "$__LINUX_ONLY"
  [ -z "$1" ] && return 1
  local id="$(flatpak list --app --columns=application | tail -n +1 | grep -i "$1" | head -1)"
  shift 1
  flatpak run "$id" "$@"
}
# Detach flatpak
flatdetach() {
  eval "$__LINUX_ONLY"
  [ -z "$1" ] && return 1
  local id="$(flatpak list --app --columns=application | tail -n +1 | grep -i "$1" | head -1)"
  shift 1
  (nohup flatpak run "$id" "$@" >/dev/null 2>&1 &)
}

# Run android app in external device
androidapp() {
    local BITRATE="${BITRATE:-8M}"
    adb wait-for-device
    if [ "$?" -ne 0 ]; then return 1; fi
    local IDLIST="$(scrcpy --list-apps 2>/dev/null | awk '/^[[:space:]]*[*-][[:space:]]+/ { line=$0; sub(/^[[:space:]]*[*-][[:space:]]+/, "", line); n=split(line, f, /[[:space:]]+/); if (n<2) next; id=f[n]; name=line; sub(/[[:space:]]+[^[:space:]]+$/, "", name); printf "%s\t%s\n", name, id }')"
    if [ "$?" -ne 0 ]; then return 1; fi
    local AAPPID="$(echo "$IDLIST" | sort -u | fzf --height 40% --layout=reverse --delimiter='\t' --with-nth=1 | cut -f2)"
    if [ "$?" -ne 0 ] || [ -z "$AAPPID" ]; then return 1; fi
    if pgrep -x scrcpy >/dev/null 2>&1; then
      (nohup scrcpy --new-display=1920x1080/200 --flex-display --no-vd-system-decorations --no-audio --turn-screen-off --stay-awake --keyboard=uhid --video-bit-rate="$BITRATE" --start-app="+$AAPPID" >/dev/null 2>&1 &)
    else
      (nohup bash -c '
      scrcpy --no-video --no-control --no-window --audio-source=output &
      AUDIO_PID="$!"
      sleep 1
      while true; do
        if ! [ "$(pgrep -x scrcpy | wc -l)" -gt 1 ]; then
          kill "$AUDIO_PID"
          break
        fi
        sleep 1
      done
      ' >/dev/null 2>&1 &)
      (nohup scrcpy --new-display=1920x1080/200 --flex-display --no-vd-system-decorations --no-audio --turn-screen-off --stay-awake --keyboard=uhid --video-bit-rate="$BITRATE" --start-app="+$AAPPID" >/dev/null 2>&1 &)
    fi
}

# Fuzzily detach an app
apprun() {
  eval "$__LINUX_ONLY"
  local -a files
  local dir file app
  while IFS= read -r dir; do
    [[ -d "$dir/applications" ]] || continue
    while IFS= read -r file; do files+=("$file"); done < <(find "$dir/applications" -iname '*.desktop' 2>/dev/null)
  done < <(printf '%s\n' "${XDG_DATA_HOME:-$HOME/.local/share}:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}" | tr ':' '\n')

  app="$(
    awk '
      function flush() {
        if (path != "" && !(base in seen)) {
          seen[base] = 1
          if (name != "" && !hide) printf "%s\t%s\n", name, path
        }
      }
      FNR == 1 { flush(); path = FILENAME; base = FILENAME; sub(/.*\//, "", base); name = ""; hide = 0; inentry = 0 }
      /^\[/ { inentry = ($0 == "[Desktop Entry]"); next }
      inentry && /^Name=/ && name == "" { name = substr($0, 6) }
      inentry && /^(NoDisplay|Hidden)=true/ { hide = 1 }
      END { flush() }
    ' "${files[@]}" | sort -f -t$'\t' -k1,1 | fzf --height 40% --layout=reverse --delimiter=$'\t' --with-nth=1 | cut -f2
  )"

  [[ -n "$app" ]] || return
  (nohup gio launch "$app" "$@" >/dev/null 2>&1 &)
}

# Packcage manager functions
__pkg_manager() { # Detect packcage manager
  [ -n "$pkg_mgr" ] && echo "$pkg_mgr" && return
  local mgr
  for mgr in brew yay paru pacman apt dnf; do
    command -v "$mgr" >/dev/null 2>&1 && echo "$mgr" && break
  done
}

pkgif() { # PacKaGe Install Fuzzyly
  local mgr
  mgr=$(__pkg_manager)
  case "$mgr" in
    brew)
      { brew formulae; brew casks; } | fzf --multi --preview 'brew info {1}' --preview-window=down:75% | xargs -ro brew install
      ;;
    yay|paru)
      "$mgr" -Slq | sort -u | fzf --multi --preview "$mgr -Sii {1}" --preview-window=down:75% | xargs -ro "$mgr" -S
      ;;
    pacman)
      "$mgr" -Slq | sort -u | fzf --multi --preview "$mgr -Sii {1}" --preview-window=down:75% | xargs -ro sudo pacman -S
      ;;
    apt)
      apt-cache pkgnames | fzf --multi --preview "apt-cache show {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo apt install
      ;;
    dnf)
      dnf repoquery --available -q --qf '%{name}\n' | fzf --multi --preview "dnf info {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo dnf install
      ;;
    *)
      echo "No supported package manager found."
      return 1
      ;;
  esac
}

pkgrf() { # PacKaGe Remove Fuzzyly
  local mgr
  mgr=$(__pkg_manager)
  case "$mgr" in
    brew)
      { brew list --formula; brew list --cask; } | fzf --multi --preview 'brew info {1}' --preview-window=down:75% | xargs -ro brew uninstall
      ;;
    yay|paru)
      "$mgr" -Qq | fzf --multi --preview "$mgr -Qi {1} 2>/dev/null" --preview-window=down:75% | xargs -ro "$mgr" -R
      ;;
    pacman)
      "$mgr" -Qq | fzf --multi --preview "$mgr -Qi {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo pacman -R
      ;;
    apt)
      dpkg-query -W -f='${Package}\n' | fzf --multi --preview "apt-cache show {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo apt remove
      ;;
    dnf)
      dnf repoquery --installed -q --qf '%{name}\n' | fzf --multi --preview "dnf info {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo dnf remove
      ;;
    *)
      echo "No supported package manager found."
      return 1
      ;;
  esac
}

pkgpf() { # PacKaGe Purge Fuzzyly
  local mgr
  mgr=$(__pkg_manager)
  case "$mgr" in
    brew)
      { brew list --formula; brew list --cask; } | fzf --multi --preview 'brew info {1}' --preview-window=down:75% | xargs -ro brew uninstall
      ;;
    yay|paru)
      "$mgr" -Qq | fzf --multi --preview "$mgr -Qi {1} 2>/dev/null" --preview-window=down:75% | xargs -ro "$mgr" -Rns
      ;;
    pacman)
      "$mgr" -Qq | fzf --multi --preview "$mgr -Qi {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo pacman -Rns
      ;;
    apt)
      dpkg-query -W -f='${Package}\n' | fzf --multi --preview "apt-cache show {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo apt purge
      ;;
    dnf)
      dnf repoquery --installed -q --qf '%{name}\n' | fzf --multi --preview "dnf info {1} 2>/dev/null" --preview-window=down:75% | xargs -ro sudo dnf remove
      ;;
    *)
      echo "No supported package manager found."
      return 1
      ;;
  esac
}

# Make .desktop file for an item
mkdesktop() {
  eval "$__LINUX_ONLY"
  # Check if arguments are passed
  if [ -z "$*" ]; then
      echo "Usage: mkdesktop <path(s)>" >&2
      return 1
  fi
  # Define local vars
  local target dir name out icon exec_line type esc

  # Loop
  for input in "$@"; do
    if [ ! -e "$input" ]; then
        echo "Error: '$input' does not exist" >&2
        continue
    fi
    target=$(realpath -- "$input") || return 1
    dir=$(dirname -- "$target")
    name=$(basename -- "$target")
    out="$(pwd)/$name.desktop"

    if [ -e "$out" ]; then
        echo "Error: '$out' already exists" >&2
        continue
    fi

    if [ -d "$target" ]; then
        type="dir"
    elif [ -x "$target" ]; then
        type="exec"
    elif [ -f "$target" ]; then
        type="file"
    else
        echo "Error: Unknown input type '$input'" >&2
        continue
    fi

    # Escape characters that are special inside a quoted Exec argument
    esc=${target//\\/\\\\}
    esc=${esc//\"/\\\"}
    esc=${esc//\`/\\\`}
    esc=${esc//\$/\\\$}
    esc=${esc//\%/%%}

    case "$type" in
        dir)
            icon="inode-directory"
            exec_line="xdg-open \"$esc\""
            ;;
        file)
            icon=$(xdg-mime query filetype "$target" 2>/dev/null | tr '/' '-')
            [ -z "$icon" ] && icon="text-x-generic"
            exec_line="xdg-open \"$esc\""
            ;;
        exec)
            icon="application-x-executable"
            exec_line="\"$esc\""
            ;;
    esac

    cat << EOF > "$out"
[Desktop Entry]
Type=Application
Name=$name
Exec=$exec_line
Path=$dir
Icon=$icon
Terminal=false
EOF

    chmod +x "$out"
    echo "Created: $out ($type)"
  done
}
