#!/usr/bin/env bash
# Freezes a finished run so it can be committed: saves metrics, harness output and
# the agent's git log next to the code, then removes the nested .git directory.
# Transcripts live in ~/.claude/projects on the machine that ran the agent, so
# metrics.txt is the only durable record of cost, tokens and tool calls.
# Usage: ./finalize.sh results/claude-5.5/impls/opus-plain
set -euo pipefail

EVAL_DIR=$(cd "$(dirname "$0")" && pwd)
impl=$(cd "$1" && pwd)

export LANG=C.UTF-8 LC_ALL=C.UTF-8
ruby "$EVAL_DIR/measure.rb" "$impl" | tee "$impl/metrics.txt"
GT_BIN="$impl/bin/gt" ruby "$EVAL_DIR/harness.rb" > "$impl/harness.txt" 2>&1 || true
git -C "$impl" log --format='%h %ad %s' --date=iso > "$impl/git-log.txt"
rm -rf "$impl/.git" "$impl/coverage"
echo "finalized: $impl"
