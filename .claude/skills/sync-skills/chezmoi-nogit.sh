#!/usr/bin/env bash
# Run chezmoi with git.autoCommit and git.autoPush off, so an add does not commit or push.
# Usage: bash chezmoi-nogit.sh [-h] <chezmoi args>   e.g. re-add <live file>... | add <live file>...
if [ "$1" = "-h" ] || [ $# -eq 0 ]; then
  sed -n 2,3p "$0"
  exit 0
fi

cfg="${TMPDIR:-/tmp}/chezmoi-nogit.$$.toml"
trap 'rm -f "$cfg"' EXIT
sed '/^\[git\]/,/^$/d' ~/.config/chezmoi/chezmoi.toml >"$cfg"
chezmoi --config "$cfg" --persistent-state ~/.config/chezmoi/chezmoistate.boltdb "$@"
