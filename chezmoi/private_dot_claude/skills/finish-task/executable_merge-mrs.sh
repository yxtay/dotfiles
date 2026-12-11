#!/bin/zsh
# Merge several GitLab MRs in order, rebasing each onto the new main first.
# Usage: merge-mrs.sh [-h] <iid>...   (run from the repo; run it in the background)
# Per MR: rebase when behind, wait for the head pipeline, squash-merge via the API.
# Prints one line per MR ("!<iid> merged <sha>") and stops on the first failure.
# Needs glab (authenticated) and python3. Network calls need the sandbox off.
[ "$1" = "-h" -o $# -eq 0 ] && {
  sed -n 2,7p "$0"; exit 0
}

field() { glab mr view "$1" --output json | python3 -c "import sys,json;d=json.load(sys.stdin);$2"; }

for i in "$@"; do
  behind=$(field $i 'print(d.get("diverged_commits_count") or 0)')
  if [ "$behind" != "0" ]; then
    glab mr rebase $i >/dev/null 2>&1 || {
      echo "!$i rebase failed"; exit 1
    }
    sleep 20 # let the new pipeline appear
  fi
  for n in $(seq 1 90); do
    s=$(field $i 'print((d.get("head_pipeline") or {}).get("status"))')
    case "$s" in success) break ;; failed | canceled)
      echo "!$i pipeline $s"; exit 1
      ;;
    esac
    sleep 10
  done
  [ "$s" = success ] || {
    echo "!$i pipeline timeout ($s)"; exit 1
  }
  glab api -X PUT "projects/:id/merge_requests/$i/merge" -f squash=true -f should_remove_source_branch=true >/dev/null 2>&1
  st=$(field $i 'print(d["state"], (d.get("merge_commit_sha") or d.get("squash_commit_sha") or "")[:7])')
  echo "!$i $st"
  case "$st" in merged*) ;; *) exit 1 ;; esac
done
