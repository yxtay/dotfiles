#!/usr/bin/env bash
# Wait for the GitLab pipeline of a commit (or ref) to finish, then print its status and jobs.
# Usage: watch_glab_pipeline.sh [-h] <sha|ref>   (run from the project repo, in the background)
# Prints "pipeline <id> <status>" then one "<job> <status>" line per job. Exit 0 on success, 1 otherwise (including a stop at a manual job).
# Needs glab (authenticated) and jq. Network calls need the sandbox off.
if [ "$1" = "-h" ] || [ $# -ne 1 ]; then
  sed -n 2,5p "$0"
  [ "$1" = "-h" ] && exit 0
  exit 2
fi

ref=$1
sha=$(git rev-parse "$ref" 2>/dev/null || echo "$ref")

# A merge on main can take a moment to start its pipeline, so look for up to 5 minutes.
id=""
for _ in $(seq 1 30); do
  id=$(glab api "projects/:id/pipelines?sha=$sha&per_page=1" | jq -r '.[0].id // empty')
  [ -n "$id" ] && break
  sleep 10
done
[ -n "$id" ] || {
  echo "no pipeline found for $sha"; exit 1
}

while :; do
  status=$(glab api "projects/:id/pipelines/$id" | jq -r '.status // empty')
  [ -n "$status" ] || {
    echo "could not read pipeline $id"
    exit 1
  }
  # manual: the pipeline waits on a gated job and will not finish by itself
  case "$status" in success | failed | canceled | skipped | manual) break ;; esac
  sleep 20
done

echo "pipeline $id $status"
glab api "projects/:id/pipelines/$id/jobs?per_page=100" | jq -r '.[] | "\(.name) \(.status)"'
[ "$status" = success ]
