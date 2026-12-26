# Deduplicate PATH entries automatically in zsh
typeset -U path PATH

# Homebrew — prepend so Homebrew tools shadow macOS system binaries in /bin and /usr/bin
# (/etc/paths.d/homebrew via path_helper appends at the end, after /bin)
if [ -x "/opt/homebrew/bin/brew" ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  [ -d "/usr/local/sbin" ] && export PATH="/usr/local/sbin:$PATH"
  [ -d "/usr/local/bin" ] && export PATH="/usr/local/bin:$PATH"
fi

# PHP Composer — globally installed packages (e.g. phpstan, laravel installer)
[ -d "$HOME/.composer/vendor/bin" ] && export PATH=$HOME/.composer/vendor/bin:$PATH

# Node — globally installed packages via npm/yarn
[ -d "$HOME/.node/bin" ] && export PATH=$HOME/.node/bin:$PATH

# Project-local binaries — disabled due to security risk (relative paths resolve from cwd)
# Use npx for Node or ./vendor/bin/ for PHP instead
# export PATH=node_modules/.bin:vendor/bin:$PATH

# User scripts and binaries (~/.local/bin is the XDG convention, ~/bin is the legacy fallback)
[ -d "$HOME/bin" ] && export PATH=$HOME/bin:$PATH
[ -d "$HOME/.local/bin" ] && export PATH=$HOME/.local/bin:$PATH

# mise — shims for the tools it installs, so they exist from the first line of
# .zshrc and in non-interactive shells; .zshrc activates mise properly later
[ -d "$HOME/.local/share/mise/shims" ] && export PATH=$HOME/.local/share/mise/shims:$PATH

export GOPATH="$HOME/.go"
[ -d "$GOPATH/bin" ] && export PATH="$PATH:$GOPATH/bin"

# pnpm — fast Node package manager, stores global binaries under ~/.local/share/pnpm
export PNPM_HOME="${HOME}/.local/share/pnpm"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac
case ":$PATH:" in
  *":$PNPM_HOME/bin:"*) ;;
  *) export PATH="$PNPM_HOME/bin:$PATH" ;;
esac

# fzf — open selected file in VS Code with ctrl-o
export FZF_DEFAULT_OPTS="--bind='ctrl-o:execute(code {})+abort'"
