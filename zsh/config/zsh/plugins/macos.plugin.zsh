if is_macos; then
  # Empty the Trash on all mounted volumes and the main HDD.
  # Also, clear Apple's System Logs to improve shell startup speed.
  # Finally, clear download history from quarantine. https://mths.be/bum
  alias emptytrash="sudo rm -rfv /Volumes/*/.Trashes; sudo rm -rfv ~/.Trash; sudo rm -rfv /private/var/log/asl/*.asl; sqlite3 ~/Library/Preferences/com.apple.LaunchServices.QuarantineEventsV* 'delete from LSQuarantineEvent'"

  # Show/hide hidden files in Finder
  alias showall="defaults write com.apple.finder AppleShowAllFiles -bool true && killall Finder"
  alias hideall="defaults write com.apple.finder AppleShowAllFiles -bool false && killall Finder"

  # Hide/show all desktop icons (useful when presenting)
  alias hidedesktop="defaults write com.apple.finder CreateDesktop -bool false && killall Finder"
  alias showdesktop="defaults write com.apple.finder CreateDesktop -bool true && killall Finder"

  # Mute / Max Volume / Lock screen
  alias stfu="osascript -e 'set volume output muted true'"
  alias pumpitup="osascript -e 'set volume output volume 100'"
  alias afk="/System/Library/CoreServices/Menu\ Extras/User.menu/Contents/Resources/CGSession -suspend"

  alias reloaddns="dscacheutil -flushcache && sudo killall -HUP mDNSResponder"

  [ -x /opt/homebrew/opt/coreutils/libexec/gnubin/ls ] \
    && alias ll="/opt/homebrew/opt/coreutils/libexec/gnubin/ls -ahlF --color --group-directories-first"

  alias dl="cd ~/Downloads"
  alias dt="cd ~/Desktop"
  alias icloud="cd ~/Library/Mobile\ Documents/com\~apple\~CloudDocs"
  alias oo='cd "$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/second-brain"'

  # Network & clipboard shortcuts
  alias localip="ipconfig getifaddr en0"
  command -v pcregrep &>/dev/null \
    && alias ifactive="ifconfig | pcregrep -M -o '^[^\t:]+:([^\n]|\n\t)*status: active'"

  copyssh() {
    require_cmd pbcopy || return 1
    [ -f "$HOME/.ssh/id_ed25519.pub" ] || { log_warn "$HOME/.ssh/id_ed25519.pub not found"; return 1; }
    pbcopy < "$HOME/.ssh/id_ed25519.pub" && log_ok "SSH public key copied"
  }
  alias shrug="echo '¯\_(ツ)_/¯' | pbcopy"
  alias fight="echo '(ง'\''̀-'\''́)ง' | pbcopy"
fi

# Reload the shell (i.e. invoke as a login shell)
alias reload="exec ${SHELL} -l"

# Print each PATH entry on a separate line
alias path='echo -e ${PATH//:/\\n}'

# Recursively delete `.DS_Store` files
alias cleanup="find . -type f -name '*.DS_Store' -ls -delete"

# Public IP & weather
command -v dig &>/dev/null && alias ip="dig +short myip.opendns.com @resolver1.opendns.com"

weather() {
  require_cmd curl || return 1
  curl -4 "wttr.in/${1:-dubai}"
}

alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias .....="cd ../../../.."
alias bk="cd $OLDPWD"

# Drop-in replacements (fall back cleanly to system tools if not installed)
if command -v bat &>/dev/null; then
  alias cat="bat --paging=never"
fi
if command -v prettyping &>/dev/null; then
  alias ping="prettyping --nolegend"
fi
