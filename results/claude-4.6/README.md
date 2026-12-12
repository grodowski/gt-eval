# Claude 4.6 generation (April 2026)

The four builds behind the post "Teaching Claude Code to Test What Breaks"
(undercover-ci.com/blog/claude-code-experiment, published 2026-04-17).

- Models: `claude-sonnet-4-6` and `claude-opus-4-6`, both at `--effort high`
- Arms: `plain` and `skill` (`skill` = the undercover plugin, now called the `undercover` arm).
  There was no `coverage`-only arm in this generation.
- Transcripts were not archived, so cost, tokens, turns and duration can't be
  re-derived from this repo; the published figures are recorded below.

## Published results (harness had 16 tests at the time)

| | Sonnet | Sonnet + UC | Opus | Opus + UC |
|---|---|---|---|---|
| Suite passing | 16/16 | 16/16 | 16/16 | 16/16 |
| First session | 13/16 | 15/16 | crashed | 15/16 |
| Fix sessions | 3 | 2 | 2 | 2 |
| Duration (incl. fixes) | 0:27 | 0:34 | 0:12 | 0:26 |
| Turns | 221 | 292 | 148 | 245 |
| Input tokens | 10M | 24.9M | 6.4M | 19.3M |
| Output tokens | 80K | 90K | 26K | 41K |
| Lib LOC | 509 | 408 | 474 | 379 |
| Test LOC | 489 | 749 | 468 | 635 |
| Tests written | 36 | 79 | 41 | 69 |
| Test/impl ratio | 0.96 | 1.84 | 0.99 | 1.68 |
| Line coverage | 94% | 100% | 78% | 100% |
| Branch coverage | 75% | 100% | 65% | 100% |
| Undercover runs | 0 | 20 | 0 | 15 |
| Cost | $5.12 | $9.99 | $4.76 | $13.66 |

## Re-check (2026-12-12)

Re-measured from the committed builds:

- LOC, test counts, ratios, line and branch coverage reproduce exactly, except
  Opus plain test LOC: 473 measured vs 468 published (ratio 1.00 vs 0.99).
- All four builds' own test suites pass.
- Against the current 23-test harness (7 `DualStackTest` cases were added on
  2026-05-16, after publication): Sonnet 23/23, Sonnet + UC 23/23,
  **Opus 21/23**, Opus + UC 23/23. Opus plain fails
  `test_log_shows_current_stack` and `test_navigation_stays_within_beta_stack`,
  consistent with the post's "failed to handle more than one gt stack" bug.
- The harness needs a UTF-8 locale (`LANG=C.UTF-8`); under an ASCII locale every
  build fails with `invalid byte sequence in US-ASCII`.
