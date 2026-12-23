#!/usr/bin/env bash
# Look for a successful pull request run of the current workflow with the files
# of this push. If in doubt (another event, no answer), the checks run.
# Env: TREE (tree of the pushed commit), GH_TOKEN (via gh auth).
set -uo pipefail

run=""
if [ "$GITHUB_EVENT_NAME" = push ] && [ -n "${TREE:-}" ]; then
    workflow="${GITHUB_WORKFLOW_REF%@*}"
    api="repos/${GITHUB_REPOSITORY}/actions/workflows/${workflow##*/}/runs"
    run="$(gh api "${api}?event=pull_request&status=success&per_page=100" \
        --jq "[.workflow_runs[] | select(.head_commit.tree_id == \"${TREE}\")][0].html_url // \"\"")" || run=""
fi

if [ -n "$run" ]; then
    echo "::notice::Skipped, because these files have already passed in ${run}"
    echo "passed=true" >> "$GITHUB_OUTPUT"
else
    echo "passed=false" >> "$GITHUB_OUTPUT"
fi
