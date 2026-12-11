#!/usr/bin/env bash
# Run chezmoi with GITHUB_TOKEN set from gh (the externals' GitHub lookups hit the rate limit without it).
# Usage: bash chezmoi-token.sh [-h] <chezmoi args>   e.g. re-add <live file>... | apply <path>...
if [ "$1" = "-h" ] || [ $# -eq 0 ]; then
  sed -n 2,3p "$0"
  exit 0
fi

if command -v gh >/dev/null; then
  GITHUB_TOKEN=$(gh auth token)
  export GITHUB_TOKEN
fi

exec chezmoi "$@"
