#!/usr/bin/env bash
# Run chezmoi with git.autoCommit and git.autoPush off (an add neither commits nor pushes) and
# GITHUB_TOKEN set from gh (the externals' GitHub lookups hit the rate limit without it).
# Usage: bash chezmoi-nogit.sh [-h] <chezmoi args>   e.g. re-add <live file>... | apply <path>...
if [ "$1" = "-h" ] || [ $# -eq 0 ]; then
  sed -n 2,4p "$0"
  exit 0
fi

if command -v gh >/dev/null; then
  GITHUB_TOKEN=$(gh auth token)
  export GITHUB_TOKEN
fi

cfg="${TMPDIR:-/tmp}/chezmoi-nogit.$$.toml"
trap 'rm -f "$cfg"' EXIT
sed '/^\[git\]/,/^$/d' ~/.config/chezmoi/chezmoi.toml >"$cfg"
chezmoi --config "$cfg" --persistent-state ~/.config/chezmoi/chezmoistate.boltdb "$@"
