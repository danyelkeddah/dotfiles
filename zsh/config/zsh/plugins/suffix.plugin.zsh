# Suffix aliases — type a filename to open it with the right tool
# e.g. typing "data.json" runs "jless data.json"

command -v jless &>/dev/null && alias -s json=jless

if command -v bat &>/dev/null; then
  alias -s md=bat
  alias -s txt=bat
  alias -s log=bat
fi

alias -s go='$EDITOR'
alias -s rs='$EDITOR'
alias -s py='$EDITOR'
alias -s js='$EDITOR'
alias -s ts='$EDITOR'
alias -s php='$EDITOR'

if command -v open &>/dev/null; then
  alias -s html=open
elif command -v xdg-open &>/dev/null; then
  alias -s html=xdg-open
fi
