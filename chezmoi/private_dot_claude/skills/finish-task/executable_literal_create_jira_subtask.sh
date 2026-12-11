#!/usr/bin/env bash
# Create a Jira sub-task with an ADF description built from sections, and link it Relates.
# Usage: create_jira_subtask.sh [-h] [--dry-run] <parent-key> <summary> <sections.json> [related-key...]
# sections.json: [["Heading", "paragraph text"], ["Heading", ["bullet", "bullet"]], ...]
# Prints the new key. --dry-run prints the JSON that would be sent and creates nothing.
# Needs acli (authenticated) and jq.
dry=0
[ "$1" = "--dry-run" ] && {
  dry=1; shift
}
if [ "$1" = "-h" ] || [ $# -lt 3 ]; then
  sed -n 2,6p "$0"
  exit 0
fi

parent=$1 summary=$2 sections=$3
shift 3

body=$(
  jq -n --arg s "$summary" --arg parent "$parent" --slurpfile secs "$sections" '
    def p($t): {type: "paragraph", content: [{type: "text", text: $t}]};
    def h($t): {type: "paragraph", content: [{type: "text", text: $t, marks: [{type: "strong"}]}]};
    def b($a): {type: "bulletList", content: ($a | map({type: "listItem", content: [p(.)]}))};
    {projectKey: ($parent | split("-")[0]), type: "Sub-task", parentIssueId: $parent, summary: $s,
      description: {type: "doc", version: 1, content: [$secs[0][] |
        (h(.[0]), (if (.[1] | type) == "array" then b(.[1]) else p(.[1]) end))]}}'
) || exit 1

if [ "$dry" = 1 ]; then
  echo "$body"
  exit 0
fi

file=$(mktemp "${TMPDIR:-/tmp}/subtask.XXXXXX") || exit 1
echo "$body" >"$file"
out=$(acli jira workitem create --from-json "$file" 2>&1)
rm -f "$file"
key=$(echo "$out" | grep -oE '[A-Z][A-Z0-9]+-[0-9]+' | head -1)
[ -n "$key" ] || {
  echo "create failed: $out" >&2; exit 1
}
for rel in "$@"; do
  acli jira workitem link create --out "$key" --in "$rel" --type Relates >/dev/null 2>&1 ||
    echo "warning: could not link $key to $rel" >&2
done
echo "$key"
