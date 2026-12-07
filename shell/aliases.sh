# Source all alias modules (aliases/*.sh and one level of subfolders, e.g. aliases/git/)
# zsh errors on an unmatched glob; null_glob makes it expand to nothing
[[ -n "${ZSH_VERSION:-}" ]] && setopt null_glob
for f in "$HOME/.config/shell/aliases/"*.sh "$HOME/.config/shell/aliases/"*/*.sh; do
  [[ -f "$f" ]] && source "$f"
done
[[ -n "${ZSH_VERSION:-}" ]] && unsetopt null_glob
