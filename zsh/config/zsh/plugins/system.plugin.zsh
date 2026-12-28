alias c="clear"
alias sizes='du -sh -c *'

if command -v open &>/dev/null; then
  alias o="open ."
elif command -v xdg-open &>/dev/null; then
  alias o="xdg-open ."
fi

# Copy pwd to clipboard
cwd() {
  pwd
  if command -v pbcopy &>/dev/null; then
    pwd | pbcopy && echo 'Copied to clipboard 📁'
  elif command -v wl-copy &>/dev/null; then
    pwd | wl-copy && echo 'Copied to clipboard 📁'
  elif command -v xclip &>/dev/null; then
    pwd | xclip -selection clipboard && echo 'Copied to clipboard 📁'
  else
    log_warn "no clipboard tool found (pbcopy/wl-copy/xclip)"
  fi
}

if command -v trash &>/dev/null; then
  rm() { trash "$@"; }
  rf() { trash -rf "$@"; }
else
  rf() { command rm -rf "$@"; }
fi
