# ===============================
# rex project sessions (actions live in rex/projects.lua)
# ===============================
# rad [project]  open (building if missing) a project session; no arg = picker in the app
# rkd [project]  kill a project session; with a name it confirms here, without one the app asks
rad() { rex do rad ${1:+project="$1"}; }
rkd() {
  if [[ -n "$1" ]]; then
    local confirm
    echo -n "💀 kill rex session '$1'? [y/N]: "
    read -r confirm
    [[ "$confirm" =~ ^[yY]$ ]] || { echo "🚫 session '$1' not killed."; return 0; }
  fi
  rex do rkd ${1:+project="$1"}
}
