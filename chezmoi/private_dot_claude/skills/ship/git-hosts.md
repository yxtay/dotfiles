# Git hosts

`ship` and `finish-task` write their commands for GitLab. The host is the one
`git remote get-url origin` names: `github.com` is GitHub, anything else GitLab. On GitHub read
"MR" as pull request, "iid" as number, and swap each command for its equivalent here.

| Step                     | GitLab (`glab`)                                             | GitHub (`gh`)                                                                      |
| ------------------------ | ----------------------------------------------------------- | ---------------------------------------------------------------------------------- |
| Find the MR for a branch | `glab mr list --source-branch <b>`                          | `gh pr list --head <b>`                                                            |
| State, draft, head sha   | `glab mr view <iid>` (`--output json`)                      | `gh pr view <n> --json state,isDraft,mergeStateStatus,headRefOid`                  |
| Mark ready               | `glab mr update <iid> --ready`                              | `gh pr ready <n>`                                                                  |
| Template                 | `.gitlab/merge_request_templates/`                          | `.github/pull_request_template.md`                                                 |
| Open                     | the `pr` skill                                              | `gh pr create --base main --title <t> --body-file <file>`                          |
| Pipeline status          | `glab ci status`                                            | `gh pr checks <n>` (`--watch` blocks until done)                                   |
| Failed job log           | `glab ci trace <job-id>`                                    | `gh run view <run-id> --log-failed`                                                |
| Note on the MR           | `glab mr note <iid> -m <text>`                              | `gh pr comment <n> --body <text>`                                                  |
| Unresolved threads       | `glab mr view <iid>`                                        | `gh api graphql` over `reviewThreads { isResolved }`                               |
| Behind `main`            | `glab mr rebase <iid>`                                      | `gh pr update-branch <n> --rebase`                                                 |
| Merge                    | `glab mr merge <iid> --squash --remove-source-branch --yes` | `gh pr merge <n> --squash --delete-branch` (`--auto` while checks run)             |
| Several, in order        | `merge_glab_mrs.sh <iid>...`                                | the merge row for each, `update-branch` and `checks --watch` between               |
| Watch `main` after merge | `watch_glab_pipeline.sh <squash-sha>`                       | `gh run list --branch main --commit <sha>`, then `gh run watch <id> --exit-status` |

The `merge_glab_mrs.sh` and `watch_glab_pipeline.sh` scripts are GitLab-only.
