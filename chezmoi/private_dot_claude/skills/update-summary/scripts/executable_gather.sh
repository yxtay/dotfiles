#!/usr/bin/env bash
# Gather the deterministic sources for update-summary into one JSON object:
#   {window:{start,end}, index_exit, mrs, prs, jira}
# Usage: gather.sh <start-date> [<end-date>]   (local YYYY-MM-DD, inclusive)
# Sources whose tool is missing or logged out yield []. Jira errors print to stderr.
set -uo pipefail

sd=${1:?usage: gather.sh <start-date> [<end-date>]}
ed=${2:-$sd}
re='^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
if ! [[ $sd =~ $re && $ed =~ $re && ! $sd > $ed ]]; then
  echo "gather.sh: need YYYY-MM-DD dates with end >= start" >&2
  exit 2
fi

# GNU date first, BSD date as fallback.
utc() { date -u -d "$1" +%FT%TZ 2>/dev/null || date -u -j -f %Y-%m-%dT%H:%M:%S%z "$1" +%FT%TZ; }
off=$(date +%z)
start=$(utc "${sd}T00:00:00${off}")
end=$(utc "${ed}T23:59:59${off}")

# Exit 9 = partial source scan with completed work retained: sessions still load.
cass index --json --no-progress-events >/dev/null 2>&1
idx=$?

orempty() { [[ -n $1 ]] && printf '%s' "$1" || printf '[]'; }

mrs='[]'
if command -v glab >/dev/null; then
  host=sgts.gitlab-dedicated.com
  # glab api -f forces POST (404); keep params in the URL. per_page=100 beats the default 20.
  mr() {
    glab api --hostname "$host" \
      "/merge_requests?$1&created_after=$start&created_before=$end&per_page=100" 2>/dev/null |
      jq --arg role "$2" '[.[] | {iid, title, source_branch, web_url, state, role: $role,
        project_path: .references.full}]'
  }
  me=$(glab api --hostname "$host" /user 2>/dev/null | jq -r '.id // empty')
  authored=$(orempty "$(mr 'scope=created_by_me&state=all' author)")
  approved='[]'
  [[ -n $me ]] && approved=$(orempty "$(mr "approved_by_ids[]=$me&state=merged" approved)")
  mrs=$(printf '%s\n%s\n' "$authored" "$approved" | jq -s 'add | unique_by([.iid, .project_path])')
fi

prs='[]'
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  prs=$(orempty "$(gh search prs --author @me --updated "$sd..$ed" --limit 100 \
    --json number,title,state,url,repository 2>/dev/null |
    jq '[.[] | {number, title, state, url, repo: .repository.nameWithOwner}]')")
fi

jira='[]'
if command -v acli >/dev/null; then
  q() {
    acli jira workitem search --limit 100 --json --jql "$2" --fields "key,summary,status" |
      jq --arg kind "$1" '[.[] | {key, summary: .fields.summary,
        status: .fields.status.name, kind: $kind}]'
  }
  s="$sd 00:00"
  e="$ed 23:59"
  moved=$(orempty "$(q transitioned "status CHANGED BY currentUser() DURING (\"$s\", \"$e\")")")
  made=$(orempty "$(q created "reporter = currentUser() AND created >= \"$s\" AND created <= \"$e\"")")
  jira=$(printf '%s\n%s\n' "$moved" "$made" | jq -s 'add')
fi

jq -n --arg start "$start" --arg end "$end" --argjson idx "$idx" \
  --argjson mrs "$mrs" --argjson prs "$prs" --argjson jira "$jira" \
  '{window: {start: $start, end: $end}, index_exit: $idx, mrs: $mrs, prs: $prs, jira: $jira}'
