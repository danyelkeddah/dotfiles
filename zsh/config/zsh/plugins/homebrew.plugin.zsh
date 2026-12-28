if is_macos && command -v brew &>/dev/null; then
  export HOMEBREW_NO_AUTO_UPDATE=1

  # Keep Brewfile in sync with interactive `brew install` / `uninstall` / `tap` / `untap`.
  # Use `command brew ...` to bypass this for throwaway installs.
  export HOMEBREW_BUNDLE_FILE_GLOBAL="$DOTFILES/packages/config/Brewfile"
  export HOMEBREW_BUNDLE_NO_DESCRIBE=1

  alias brews="brew services"
  alias brewu='brew update && brew upgrade && brew cleanup && brew doctor'

  brew() {
    command brew "$@"
    local rc=$?
    [ "$rc" -ne 0 ] && return "$rc"
    [ -f "$HOMEBREW_BUNDLE_FILE_GLOBAL" ] || return 0

    local cmd="${1:-}"
    case "$cmd" in
      install|uninstall|remove|rm|tap|untap) ;;
      *) return 0 ;;
    esac
    shift

    local explicit="" arg
    local -a pkgs=()
    for arg in "$@"; do
      case "$arg" in
        -h|--help) return 0 ;;
        --cask|--casks) explicit="cask" ;;
        --formula|--formulae) explicit="formula" ;;
        -*) ;;
        *) pkgs+=("$arg") ;;
      esac
    done
    [ "${#pkgs[@]}" -eq 0 ] && return 0

    local pkg kind
    _brewfile_has() {
      awk -v k="$1" -v p="$2" '
        $1 == k && ($2 == "\"" p "\"" || $2 == "\"" p "\",") { found=1; exit }
        END { exit !found }
      ' "$HOMEBREW_BUNDLE_FILE_GLOBAL"
    }

    case "$cmd" in
      install)
        for pkg in "${pkgs[@]}"; do
          if [ "$explicit" = "cask" ] \
            || { [ -z "$explicit" ] && command brew list --cask --versions "${pkg##*/}" >/dev/null 2>&1; }; then
            kind="cask"
          else
            kind="brew"
          fi
          _brewfile_has "$kind" "$pkg" \
            || command brew bundle add -g --"$( [ "$kind" = "cask" ] && echo cask || echo formula )" "$pkg" >/dev/null 2>&1
        done
        ;;
      uninstall|remove|rm)
        local -a flag=()
        [ -n "$explicit" ] && flag=("--$explicit")
        command brew bundle remove -g "${flag[@]}" "${pkgs[@]}" >/dev/null 2>&1
        ;;
      tap)
        pkg="${pkgs[1]}"
        _brewfile_has tap "$pkg" \
          || command brew bundle add -g --tap "$pkg" >/dev/null 2>&1
        ;;
      untap)
        command brew bundle remove -g --tap "${pkgs[@]}" >/dev/null 2>&1
        ;;
    esac
    unfunction _brewfile_has 2>/dev/null || true
    return 0
  }
fi
