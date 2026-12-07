# ===============================
# rex helpers (system-specific)
# ===============================
# _rex_tabs <session> <dir> <dev command>
#   adds nvim and shell tabs (after a claude tab); the dev server runs in a minimised floating pane on the shell tab
_rex_tabs() {
  local s="$1" dir="$2" dev="$3" win layer blk
  rex window new -s "$s" -c "$dir" --focus=false -- nvim >/dev/null
  win=$(rex window new -s "$s" -c "$dir" --focus=false --json | jq -r .window_id)
  read -r layer blk < <(rex api call -s "$s" session.new_layer "$(jq -nc --arg w "$win" --arg d "$dir" \
    '{window_id:$w,bounds:[0.1,0.1,0.8,0.6],layout:{block:{flavor:"com.superlogical.terminal.shell",options:{cwd:$d}}}}')" |
    jq -r '"\(.layer_id) \(.block_ids[0])"')
  sleep 1 # shortcut: fixed wait for the shell prompt, poll rex capture if flaky
  rex send -s "$s" -b "$blk" "$dev" && rex send-key -s "$s" -b "$blk" enter
  rex api call -s "$s" session.set_layer_state "$(jq -nc --arg l "$layer" '{layer_id:$l,state:"minimized"}')" >/dev/null
}

# rad <ops|battery>
#   open the session in the Rex app, building it first if it doesn't exist
rad() {
  local name="$1" a b
  case "$name" in
    ops)     a="$HOME/Projects/ops/api"; b="$HOME/Projects/ops/web" ;;
    battery) a="$HOME/Projects/battery/back-end"; b="$HOME/Projects/battery/front-end" ;;
    *) echo "Usage: rad ops | battery"; return 1 ;;
  esac

  if ! rex ls --json | jq -e --arg s "$name" '.sessions[] | select(.label == $s)' >/dev/null; then
    echo "✨ Creating session: $name"
    rex new "$name" -c "$a" -- claude >/dev/null || return 1
    _rex_tabs "$name" "$a" "npm run start:dev"
    rex window new -s "$name" -c "$b" --focus=false -- claude >/dev/null
    _rex_tabs "$name" "$b" "npm run dev"
  fi

  local id
  id=$(rex ls --json | jq -r --arg s "$name" '.sessions[] | select(.label == $s) | .session_id')
  rex do session.select session_id="$id" 2>/dev/null || echo "ℹ️  switch to session '$name' in the Rex app (enable Remote Control to automate this)"
}

# rkd <ops|battery>
#   kill a session (permanent)
rkd() {
  local session
  case "$1" in
    ops|battery) session="$1" ;;
    *) echo "Usage: rkd ops | battery"; return 1 ;;
  esac

  if ! rex ls --json | jq -e --arg s "$session" '.sessions[] | select(.label == $s)' >/dev/null; then
    echo "ℹ️  no '$session' session running"
    return 0
  fi

  local confirm
  echo -n "💀 kill rex session '$session'? [y/N]: "
  read -r confirm
  if [[ "$confirm" =~ ^[yY]$ ]]; then
    echo "⚡ $ rex kill $session"
    rex kill "$session" && echo "✅ session '$session' killed."
  else
    echo "🚫 session '$session' not killed."
  fi
}
