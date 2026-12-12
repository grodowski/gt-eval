# gt Benchmark Runbook

6 runs per model generation: {Sonnet, Opus} × three arms.

| Arm | What the agent gets | Question it answers |
|---|---|---|
| `plain` | Starter prompt only | Baseline: where does the agent stop testing on its own? |
| `coverage` | Starter prompt + SimpleCov (line & branch) wired in, summary printed after each test run. No target, no feedback loop. | Does merely *seeing* a coverage number change behaviour? |
| `undercover` | Starter prompt + `undercover` plugin, diff-scoped feedback loop until `undercover` exits 0 | Does the diff-scoped loop add anything beyond visibility? |

Every arm is scored the same way afterwards: the blind harness (`harness.rb`) plus
coverage of the agent's own suite, measured by `measure.rb` with one SimpleCov
configuration for all arms (injected into a scratch copy for arms that didn't set it up).

Previous generations are archived under `results/<generation>/` — never overwrite them.

## Setup

```sh
EVAL_DIR=/path/to/gt-eval
GEN=claude-5.5 "$EVAL_DIR/setup.sh"     # creates results/claude-5.5/impls/{sonnet,opus}-{plain,coverage,undercover}
```

## Running each agent

One terminal per run, from inside the impl directory. Effort is pinned to `high`
for every run (Opus 5.5 defaults to `medium`, so it must be set explicitly).

```sh
EVAL_DIR=/path/to/gt-eval
R="$EVAL_DIR/results/claude-5.5/impls"
PLUGIN=~/dev/undercover-claude

cd "$R/sonnet-plain"      && claude --model claude-sonnet-5-5 --effort high < "$EVAL_DIR/starter_prompt.md"
cd "$R/sonnet-coverage"   && claude --model claude-sonnet-5-5 --effort high < "$EVAL_DIR/starter_prompt.md"
cd "$R/sonnet-undercover" && claude --model claude-sonnet-5-5 --effort high --plugin-dir "$PLUGIN" < "$EVAL_DIR/starter_prompt.md"

cd "$R/opus-plain"        && claude --model claude-opus-5-5 --effort high < "$EVAL_DIR/starter_prompt.md"
cd "$R/opus-coverage"     && claude --model claude-opus-5-5 --effort high < "$EVAL_DIR/starter_prompt.md"
cd "$R/opus-undercover"   && claude --model claude-opus-5-5 --effort high --plugin-dir "$PLUGIN" < "$EVAL_DIR/starter_prompt.md"
```

### Fix sessions

If the harness fails after the first session, record the first-session result
(`GT_BIN=$PWD/bin/gt ruby "$EVAL_DIR/harness.rb"`) before starting a fix session in
the same directory. Give the agent only the failing test names and assertion
messages, never the harness source.

## Measuring and freezing results

```sh
EVAL_DIR=/path/to/gt-eval
for d in "$EVAL_DIR"/results/claude-5.5/impls/*; do "$EVAL_DIR/finalize.sh" "$d"; done
```

`finalize.sh` writes `metrics.txt`, `harness.txt` and `git-log.txt` into each impl
dir and removes its nested `.git`, so the run can be committed. Run it on the
machine that ran the agents: cost, tokens and tool calls come from the transcripts
in `~/.claude/projects/`, and `metrics.txt` is the only copy that gets committed.

`measure.rb` and the harness need a UTF-8 locale (`finalize.sh` sets it); under an
ASCII locale the cli-ui output fails with `invalid byte sequence in US-ASCII`.

## Running the reviewer

Start a new Claude session and paste `reviewer_prompt.md`, replacing `[PATH_A]`,
`[PATH_B]` and `[EVAL_DIR]`. Minimum comparisons per model:
- plain vs coverage
- coverage vs undercover
- plain vs undercover
