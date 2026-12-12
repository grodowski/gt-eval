#!/usr/bin/env bash
# Creates clean impl directories for one model generation.
# Usage: GEN=claude-5.5 ./setup.sh          # all models × arms
#        GEN=claude-5.5 ./setup.sh opus     # only opus-* dirs
# Impl dirs land in results/$GEN/impls/<model>-<arm>.
set -euo pipefail

EVAL_DIR=$(cd "$(dirname "$0")" && pwd)
GEN=${GEN:-claude-5.5}
MODELS=${1:-"sonnet opus"}
ARMS="plain coverage undercover"

for model in $MODELS; do
  for arm in $ARMS; do
    impl="$EVAL_DIR/results/$GEN/impls/$model-$arm"
    rm -rf "$impl"
    # Claude Code keys project memory/transcripts by path with non-alphanumerics replaced by "-"
    project_key=$(echo "$impl" | sed 's|[^a-zA-Z0-9]|-|g')
    rm -rf "$HOME/.claude/projects/$project_key"
    mkdir -p "$impl/.claude"
    cp "$EVAL_DIR/agent_settings.json" "$impl/.claude/settings.json"
    git -C "$impl" init -q -b main
    git -C "$impl" commit -q --allow-empty -m "Initial commit"

    case "$arm" in
      coverage)
        cp "$EVAL_DIR/arms/coverage/Gemfile" "$EVAL_DIR/arms/coverage/CLAUDE.md" "$impl/"
        bundle install --quiet --gemfile="$impl/Gemfile"
        ;;
      undercover)
        cp "$EVAL_DIR/arms/undercover/Gemfile" "$EVAL_DIR/arms/undercover/CLAUDE.md" "$impl/"
        echo "-c $(git -C "$impl" rev-parse HEAD)" > "$impl/.undercover"
        bundle install --quiet --gemfile="$impl/Gemfile"
        ;;
    esac
    echo "ready: $impl"
  done
done
