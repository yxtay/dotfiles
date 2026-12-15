#!/usr/bin/env bash
# Merge several GitLab MRs in order, rebasing each onto the new main first.
# Usage: merge_glab_mrs.sh [-h] [-n] <iid>...   (run from the project repo, in the background)
# Per MR: rebase, wait for the new pipeline, squash-merge via the API. With -n, stop before the merge.
# Prints one line per MR ("!<iid> merged <sha>", or "!<iid> ready" with -n) and stops on the first failure.
# Needs glab (authenticated) and python3. Network calls need the sandbox off.
nomerge=0
[ "$1" = "-n" ] && {
  nomerge=1
  shift
}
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

# Why an MR cannot merge: "conflict" means rebase it locally, then push and rerun.
why() { field "$1" 'print(d.get("detailed_merge_status"), d.get("merge_error") or "")'; }

for i in "$@"; do
  # A merge-result pipeline reports a temporary merge commit as its sha, never the MR head, so
  # a new pipeline is recognised by its id, not its sha.
  read -r pre pres <<<"$(field "$i" 'hp=d.get("head_pipeline") or {};print(hp.get("id"),hp.get("status"))')"
  # Always request the rebase: a lazily computed "behind" count can read 0 right after a merge.
  glab api -X PUT "$mr/$i/rebase" >/dev/null 2>&1 || {
    echo "!$i rebase failed: $(why "$i")"
    exit 1
  }
  sleep 5 # let rebase_in_progress turn true
  nopipe=0
  for _ in $(seq 1 90); do
    read -r rip hid s <<<"$(field "$i" 'hp=d.get("head_pipeline") or {};print(d.get("rebase_in_progress"),hp.get("id"),hp.get("status"))')"
    if [ "$rip" = True ]; then
      sleep 10
      continue
    fi
    # No new pipeline yet.
    if [ "$hid" = "$pre" ]; then
      # Already running (e.g. just pushed): wait it out; a rebase may cancel it first.
      case "$pres" in running | pending)
        case "$s" in success | skipped) break ;; failed)
          echo "!$i pipeline failed"
          exit 1
          ;;
        esac
        sleep 10
        continue
        ;;
      esac
      nopipe=$((nopipe + 1))
      if [ $nopipe -ge 12 ]; then
        # A rebase that changed nothing starts no pipeline: the existing green one still counts.
        case "$s" in success | skipped) break ;; esac
        echo "!$i no new pipeline after the rebase (last: $s): $(why "$i")"
        exit 1
      fi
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
  [ $nomerge = 1 ] && {
    echo "!$i ready"
    continue
  }
  out=$(glab api -X PUT "$mr/$i/merge" -f squash=true -f should_remove_source_branch=true 2>&1) || {
    echo "!$i merge failed: $out ($(why "$i"))"
    exit 1
  }
  for _ in 1 2 3 4 5 6; do # the merge can finish asynchronously
    st=$(field "$i" 'print(d["state"], (d.get("merge_commit_sha") or d.get("squash_commit_sha") or ""))')
    case "$st" in merged*) break ;; esac
    sleep 5
  done
  echo "!$i $st"
  case "$st" in merged*) ;; *) exit 1 ;; esac
done
