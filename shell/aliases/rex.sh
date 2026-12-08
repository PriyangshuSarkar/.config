# ===============================
# rex project sessions (actions live in rex/projects.lua)
# ===============================
# rad [project]  open (building if missing) a project session; no arg = picker in the app
# rkd [project]  kill a project session; with a name it confirms here, without one the app asks

# Run an action against the Rex app client: the actions select a tab in the
# app, which a bare CLI call can't do ("no client is targeted").
_rexdo() {
  local action="$1" project="$2" client
  client=$(rex client ls --json | jq -r 'first(.clients[] | select(.info.kind == "app" and .connection_state == "connected")).client_id')
  rex -C "$client" do "$action" ${project:+project="$project"}
}

rad() { _rexdo rad "$1"; }

rkd() {
  if [[ -n "$1" ]]; then
    local confirm
    echo -n "💀 kill rex session '$1'? [y/N]: "
    read -r confirm
    [[ "$confirm" =~ ^[yY]$ ]] || { echo "🚫 session '$1' not killed."; return 0; }
  fi
  _rexdo rkd "$1"
}
