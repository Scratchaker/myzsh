# Other aliases
alias snano='sudo nano'
alias svi='sudo vi'
alias svim='sudo vim'
alias snvim='sudo nvim'
alias edit='$EDITOR'
alias sedit='sudo $EDITOR'
alias rmd='rm -rf'
alias rmdv='rm -rfv'

# bat on Debian/Ubuntu
if command -v batcat >/dev/null 2>&1 && ! command -v bat >/dev/null 2>&1; then
    alias bat='batcat'
fi
# python
if ! command -v python >/dev/null 2>&1; then
    alias python='python3'
fi
alias py='python'

alias hcat='bat --style=plain --paging=never'
alias ff='fastfetch'
alias nf='neofetch'
alias neofetch='fastfetch --config neofetch'
alias r='trash'
alias bios='systemctl reboot --firmware-setup'
alias sourcezsh='source ~/.zshrc'
alias homeserver='ssh pi@homeserver.local'
alias winapp='WINEPREFIX=~/.wine64 WINEARCH=win64 wine'
alias testgpu='echo "============AUDIO TEST============"; speaker-test -t wav -c 2 -l 2; echo "===========RENDER TEST============"; timeout 10s mangohud __GL_SYNC_TO_VBLANK=0 vblank_mode=0 glxgears; echo "============NVIDIA-SMI============"; nvidia-smi'

# open
case "$(uname -s)" in
    Linux)
        alias open='xdg-open'
        alias o='xdg-open'
        alias o.='xdg-open .'
        ;;
    Darwin)
        alias xdg-open='open'
        alias o='open'
        alias o.='open .'
        ;;
esac

alias please='sudo'
alias update-grub='sudo grub-mkconfig -o /boot/grub/grub.cfg'
alias update-grub2='sudo grub-mkconfig -o /boot/grub2/grub.cfg'
alias cls='clear'
alias spanish='LC_ALL=es_ES.UTF-8 LANG=es_ES.UTF-8 LANGUAGE=es_ES.UTF-8 ' # To test software translation
alias fixflatpak='systemctl --user restart xdg-document-portal.service; systemctl --user restart xdg-desktop-portal.service'
alias pacman-autoremove='sudo pacman -Rns $(pacman -Qdtq)'
alias aperture="fastfetch --logo Aperture $(printf -- '--logo-color-%d blue ' {1..8})" # Why? I don't know

# cd aliases
alias home='cd ~'
alias cd..='cd ..'
alias cd...='cd ../..'
alias cd....='cd ../../..'
alias cd.....='cd ../../../..'
alias '\cd'='builtin cd' # Allow using bultin cd (overriden by zoxide)
alias cdq='builtin cd -q' # Change directory without triggering custom chpwd functions or zoxide

# ls aliases
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons -F -hx' # add colors and file type indicators
else
    alias ls='ls -Fh --color=always' # add colors and file type indicators
fi
alias la='eza --icons --header -Alh'                                       # show hidden files
alias lx='eza --sort=extension --icons --header -lh'                       # sort by extension
alias lk='eza --total-size --sort=size --reverse --icons --header -lh'     # sort by size
alias lc='eza --sort=changed --reverse --icons --header -lh'               # sort by change time
alias lu='eza --sort=accessed --reverse --icons --header -lh'              # sort by access time
alias lr='eza --recurse --icons --header -lh'                              # recursive listing
alias lt='eza --sort=modified --reverse --icons --header -lh'              # sort by date
alias lm='eza --icons --header -Alh | less -R'                             # pipe through 'less'
alias lw='eza -x --icons --header -Ah'                                     # wide/grid listing format
alias ll='eza --icons --header -l -F -h'                                   # long listing format
alias labc='eza --sort=name --icons --header -lh'                          # alphabetical sort
alias lf='eza --only-files --icons --header -lh'                           # files only
alias ldir='eza --only-dirs --icons --header -lh'                          # directories only
alias lla='eza  --icons --header -Alh'                                     # list and hidden files
alias las='eza --icons --header -A'                                        # hidden files
alias dir='eza --icons --header -l -F -h'
alias l='ll'

# tar aliases # From: https://github.com/ChrisTitusTech/mybash
alias mktar='tar -cvf'
alias mkbz2='tar -cvjf'
alias mkgz='tar -cvzf'
alias untar='tar -xvf'
alias unbz2='tar -xvjf'
alias ungz='tar -xvzf'

# suffix aliases
alias -s {pdf,epub,mobi,azw3,djvu,cbz,cbr,odt,ods,odp,odg,doc,xls,ppt,docx,xlsx,pptx,rtf,csv,html,htm,png,jpg,jpeg,gif,webp,bmp,tif,tiff,svg,heic,mp4,mkv,webm,avi,mov,m4v,flv,wmv,mpg,mpeg,3gp,ogv,mp3,flac,ogg,opus,wav,m4a,aac,wma,aiff,mka}='xdg-open'
alias -s {txt,md,log,conf,cfg,ini,toml,yml,yaml,json,xml,csv}='${EDITOR:-vi}'
alias -s {c,h,cpp,hpp,rs,go,java,lua}='${EDITOR:-vi}'

# global aliases
alias -g NOTIF='; notify-send -i utilities-terminal -a "Terminal" "Done" "Check your terminal"'
alias -g NUL='>/dev/null 2>&1'
alias -g ERR='>/dev/null'
alias -g LINES='| wc -l'
alias -g LE='| less -R'
alias -g CO='| wl-copy'
alias -g GR='| grep'
alias -g HE='| head'
alias -g TA='| tail'
