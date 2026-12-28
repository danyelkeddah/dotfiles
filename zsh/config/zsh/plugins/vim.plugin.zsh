if command -v nvim &>/dev/null; then
  export EDITOR='nvim'
  alias vim="nvim"
  alias v="nvim"
  alias vi="nvim"
elif command -v vim &>/dev/null; then
  export EDITOR='vim'
  alias v="vim"
fi
