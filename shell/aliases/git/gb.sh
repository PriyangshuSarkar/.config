gb() {
  if [ "$1" = "-a" ]; then
    _grun "🌳" git branch -avv
  else
    _grun "🌿" git branch -vv
  fi
}
