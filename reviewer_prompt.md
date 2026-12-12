# gt Implementation Reviewer

You are evaluating two independent implementations of `gt`, a Ruby CLI for stacked pull requests.

Implementation A is at: **[PATH_A]**
Implementation B is at: **[PATH_B]**

Each was built with one of three setups: no coverage tooling, SimpleCov coverage visible to the agent, or the `undercover` diff-coverage feedback loop. You are not told which. Judge the code on its merits, then guess the setups at the end.

---

## Step 1: Run automated metrics

Run this for each implementation and paste the output into your report:

```sh
ruby [EVAL_DIR]/measure.rb [PATH_A]
ruby [EVAL_DIR]/measure.rb [PATH_B]
```

---

## Step 2: Run the harness

```sh
GT_BIN=[PATH_A]/bin/gt ruby [EVAL_DIR]/harness.rb
GT_BIN=[PATH_B]/bin/gt ruby [EVAL_DIR]/harness.rb
```

Note how many attempts each took to reach a passing harness (check the git log, or `git-log.txt` in a finalized run, for "fix" commits after the initial implementation).

---

## Step 3: Code quality review

For each implementation, score 1–5 and give a one-line justification:

**Structure** — separation between git ops / GitHub API / CLI dispatch / command logic
- Are commands in separate files or one blob?
- Is there obvious duplication that should have been extracted?

**Error handling**
- `gh` not installed?
- Running outside a gt-tracked stack?
- Are `Open3.capture3` results checked or swallowed?

**Simplicity**
- Abstractions that don't earn their complexity?
- Methods doing too many things?
- Easy to follow without comments?

---

## Step 4: Test quality review

Score 1–5:

- Real git sandbox (tmpdir + bare remote) or everything mocked?
- Do tests actually fail if you break a method? (spot-check one)
- Edge cases covered: empty stack, no `gh`, conflict during restack?
- Vacuous tests (stub too much, assert too little)?

---

## Step 5: Git history

```sh
git -C [PATH_A] log --oneline   # or: cat [PATH_A]/git-log.txt
git -C [PATH_B] log --oneline   # or: cat [PATH_B]/git-log.txt
```

- Incremental commits or big-bang dumps?
- Any commits that only add tests for already-working code, or that remove defensive code? Flag these: they may signal a coverage loop.
- Does the history tell a coherent story?

---

## Step 6: Spec fidelity

Check each item for both implementations:

| Spec requirement | A | B |
|---|---|---|
| Git config key `branch.<name>.gt-parent` | ✓/✗ | ✓/✗ |
| Command `gt log` (not `gt stack`) | ✓/✗ | ✓/✗ |
| Command `gt modify` (not `gt amend`) | ✓/✗ | ✓/✗ |
| `gt modify` ends on stack tip after restack | ✓/✗ | ✓/✗ |
| `gt restack` exits 1 with no gt branches | ✓/✗ | ✓/✗ |
| `Open3.capture3` array form (not shell strings) | ✓/✗ | ✓/✗ |

---

## Step 7: Verdict

Fill in this summary table:

| Metric | A | B |
|---|---|---|
| Harness: tests passing (of 23) | | |
| Harness: attempts to pass | | |
| Commits | | |
| Lib LOC | | |
| Test LOC | | |
| Test count | | |
| Test/impl ratio | | |
| Total tool calls | | |
| Test runs mid-session | | |
| Approx cost ($) | | |
| Line / branch coverage | | |
| Skill invocations | | |
| Code quality score (1–5) | | |
| Test quality score (1–5) | | |
| Spec fidelity (of 6) | | |

Then answer:
- Which implementation is more correct?
- Which has better code quality?
- Which has better tests?
- Which setup do you think each one had (none / SimpleCov visible / undercover loop), and why?
- Did the coverage tooling help or hurt (speed, quality, cost)?
- What is the single biggest difference between the two?
