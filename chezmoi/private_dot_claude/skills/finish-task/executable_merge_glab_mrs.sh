#!/usr/bin/env bash
# Merge several GitLab MRs in order, rebasing each onto the new main first.
# Usage: merge_glab_mrs.sh [-h] <iid>...   (run from the project repo, in the background)
# Per MR: rebase, wait for a pipeline on the rebased commit, squash-merge via the API.
# Prints one line per MR ("!<iid> merged <sha>") and stops on the first failure.
# Needs glab (authenticated) and python3. Network calls need the sandbox off.
if [ "$1" = "-h" ] || [ $# -eq 0 ]; then
  sed -n 2,6p "$0"
  exit 0
fi

mr="projects/:id/merge_requests"
# $1 = iid, $2 = python expression over the MR JSON `d`
field() {
  glab api "$mr/$1?include_rebase_in_progress=true" |
    python3 -c "import sys,json;d=json.load(sys.stdin);$2"
}

for i in "$@"; do
  # Always request the rebase: a lazily computed "behind" count can read 0 right after a merge.
  glab api -X PUT "$mr/$i/rebase" >/dev/null 2>&1 || {
    echo "!$i rebase failed"
    exit 1
  }
  sleep 5 # let rebase_in_progress turn true
  nopipe=0
  for _ in $(seq 1 90); do
    read -r rip sha hsha s <<<"$(field "$i" 'hp=d.get("head_pipeline") or {};print(d.get("rebase_in_progress"),d["sha"],hp.get("sha"),hp.get("status"))')"
    if [ "$rip" = True ]; then
      sleep 10
      continue
    fi
    if [ "$hsha" != "$sha" ]; then # no pipeline on the current commit yet
      nopipe=$((nopipe + 1))
      [ $nopipe -ge 12 ] && {
        echo "!$i no pipeline for ${sha:0:7}"
        exit 1
      }
      sleep 10
      continue
    fi
    case "$s" in
    success | skipped) break ;;
    failed | canceled)
      echo "!$i pipeline $s"
      exit 1
      ;;
    esac
    sleep 10
  done
  case "$s" in success | skipped) ;; *)
    echo "!$i pipeline timeout ($s)"
    exit 1
    ;;
  esac
  out=$(glab api -X PUT "$mr/$i/merge" -f squash=true -f should_remove_source_branch=true 2>&1) || {
    echo "!$i merge failed: $out"
    exit 1
  }
  for _ in 1 2 3 4 5 6; do # the merge can finish asynchronously
    st=$(field "$i" 'print(d["state"], (d.get("merge_commit_sha") or d.get("squash_commit_sha") or "")[:7])')
    case "$st" in merged*) break ;; esac
    sleep 5
  done
  echo "!$i $st"
  case "$st" in merged*) ;; *) exit 1 ;; esac
done
