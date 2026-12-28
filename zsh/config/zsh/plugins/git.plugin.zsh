command -v git &>/dev/null || return 0

alias g="git"
alias gl="git log --oneline --decorate --color"
alias glt='git describe --tags --abbrev=0'
alias gpull="git pull"
alias gpush="git push"
alias gpr="git pull --rebase"
alias gadd="git add ."
alias commit="git add . && git commit -m"
alias gca="git add . && git commit -av"
alias wip="commit 'WIP 👷‍♂️'"

gs() {
  if [ -n "$1" ]; then
    if typeset -f z >/dev/null; then
      z "$1"
    else
      cd "$1" || return 1
    fi
  fi

  if git rev-parse --git-dir >/dev/null 2>&1 && command -v "${EDITOR:-nvim}" &>/dev/null; then
    "${EDITOR:-nvim}" '+Gedit :'
  else
    git status
  fi
}

gco() {
  if [ -n "$1" ]; then
    git checkout "$1"
    return
  fi
  require_cmd fzf || return 1
  local branch
  branch="$(git branch -vv | fzf | awk '{print $1}')"
  [ -n "$branch" ] && git checkout "$branch"
}

gbd() {
  if [ -n "$1" ]; then
    git branch -d "$1"
    return
  fi
  require_cmd fzf || return 1
  local selected confirmation
  selected="$(git branch -vv | fzf | awk '{print $1}' | sed "s/.* //")"
  [ -z "$selected" ] && return
  echo "Are you sure you would like to delete branch [\e[0;31m$selected\e[0m]? (Type 'delete' to confirm)"
  read confirmation
  if [[ "$confirmation" == "delete" ]]; then
    git branch -D "$selected"
  fi
}

# Discard all unstaged changes & untracked files to trash bin
# Requires `trash` so files can be restored if needed later
nah() {
  require_cmd trash || return 1
  echo "Are you sure you would like to discard/delete all unstaged changes & untracked files? (Type 'y' to confirm)"
  local confirmation
  read confirmation
  if [[ "$confirmation" == "y" ]]; then
    local -a files
    files=("${(@f)$(git ls-files --modified --other --exclude-standard)}")
    if (( ${#files[@]} > 0 )) && [[ -n "${files[1]}" ]]; then
      trash -rf -- "${files[@]}" || return 1
    fi
    git reset --hard
    git clean -qf
  fi
}
