# ===============================
# auto-completion for branches
# ===============================
# zsh-only (_arguments/compdef); bash skips it
if [[ -n "${ZSH_VERSION:-}" ]]; then
  _git_branch_completion() {
    local branches
    branches=($(_gbranches))
    _arguments "1:branch name:(${branches[*]})"
  }

  compdef _git_branch_completion gsw gdel gn
fi
