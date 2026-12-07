# ===============================
# auto-completion for branches
# ===============================
# first argument only, in both shells
if [[ -n "${ZSH_VERSION:-}" ]]; then
  _git_branch_completion() {
    local branches
    branches=($(_gbranches))
    _arguments "1:branch name:(${branches[*]})"
  }

  compdef _git_branch_completion gsw gdel gn
else
  _git_branch_completion() {
    [[ $COMP_CWORD -eq 1 ]] || return 0
    COMPREPLY=($(compgen -W "$(_gbranches 2>/dev/null)" -- "${COMP_WORDS[COMP_CWORD]}"))
  }

  complete -F _git_branch_completion gsw gdel gn
fi
