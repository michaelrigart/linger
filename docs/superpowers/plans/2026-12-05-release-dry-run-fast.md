# One real build in the release dry-run suite (Linger port) Implementation Plan

**Status:** Implemented ([PR #8](https://github.com/michaelrigart/linger/pull/8)); completed, do not run again

**Goal:** Linger's `scripts/tests/test-release-dry-run` runs scenarios c, d, d2 and i on the fast
stub build instead of a real signed build, behind a guard that fails the suite when a `--fast`
scenario reaches a real build, so scenario a is the suite's one real signed build.

**Architecture:** No design of its own. Muninn's change to the same suite is ported line for line:
a guard `xcodebuild` on `PATH` for every `--fast` scenario, a check in `run_release` for the
guard's marker, and the four scenarios switched to `--fast` with the `$fast_build` prefix on each
of their eight `run_release` calls. `scripts/release` is not changed.

**Tech Stack:** Bash. The suite stays compatible with bash 3.2 (macOS's `/bin/bash`); a run
may use a newer bash from `PATH`, so a run alone does not prove that.

**Spec (canonical):** Muninn's
[`docs/superpowers/specs/2026-12-05-deletion-path-tests-design.md`](https://github.com/michaelrigart/muninn/blob/bde820fac287a5951ad72f35161f04742af6724e/docs/superpowers/specs/2026-12-05-deletion-path-tests-design.md),
signed at `bde820fac287a5951ad72f35161f04742af6724e` (on Muninn's `main` at the same path once its
PR #9 merges). This plan is its increment I3 and covers its sections 4 ("The release dry-run
suite") and 5 ("The ports"). Its Mandate allows this increment to touch
`scripts/tests/test-release-dry-run` and `docs/superpowers/plans/` only.

## Global Constraints

- **Source:** Muninn's commit "Run four release scenarios on the fast build behind a real-build
  guard", `scripts/tests/test-release-dry-run` only: `152f59e776ba5126df9f33731ab69705fefd1c91`
  ([on the forge](https://github.com/michaelrigart/muninn/commit/152f59e776ba5126df9f33731ab69705fefd1c91)).
  It was `8c48a0cc4cbee60e30f5369ace427ff601eb8601` when this plan was first written; a reworded
  earlier commit upstream gave it a new id, with the same content. Every `<SOURCE>` below means
  this change, and `git show <SOURCE>` runs in a Muninn clone.
- **Start condition** (the spec's Increments: each port starts once I1's suite passes on I1's
  branch): Muninn's suite passed on that content, `475 of 475 cases passed` in `real 315.56`
  seconds, against `real 686.40` on Muninn's `main`, as reported for Muninn's PR #9.
- **Parity is checked by content, not by commit range**, so a rebase upstream changes nothing:
  Linger's suite after this change, with the app's name substituted, matches Muninn's suite at the
  ref it is checked against. Task 3 checks against Muninn's branch before the pre-merge review;
  the PR's "Check by hand" gives the command for the same check against Muninn's `main`, run once
  Muninn's PR merges and before this one does.
- Only `scripts/tests/test-release-dry-run` and this plan change. No CHANGELOG entry: nothing a
  user sees changes.
- The suite runs outside any agent sandbox, with
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`: scenario a signs with the keychain.
- No edit to the suite while a run of it is in progress: bash reads a running script as it goes,
  and every scenario snapshots the working tree.
- Wall times are measured on a shared machine. The PR states whether another release suite was
  running at the time of each measurement.

## Differences from Muninn

Linger's suite at the start point was diffed in full against Muninn's at `<SOURCE>~1`.

- Around the stubs (`$bin`, `$nosec`, `$fast_build`), `new_scenario`, `run_release` and scenarios
  c, d, d2 and i the two files are the same except for the app's name: `Linger` and `linger` in
  the stub build's app path, asset names, cask path and tap commit message where Muninn has
  `Muninn` and `muninn`. The ported lines name no app, so they apply unchanged.
- Linger's suite has no zap-stanza checks: no `zap_is_settings_only` helper (9 lines) and none of
  its four cases in scenario a (10 lines). So Linger's lines run 9 lower than Muninn's from the
  top of the file to scenario a's cask checks (where `base_path`, the guard, `new_scenario` and
  `run_release` land), and 19 lower from there on (scenarios c, d, d2 and i). Scenario a is
  untouched by this change either way.
- Scenario a's check that the printed section holds only the fixture's text looks for a phrase
  from Linger's own CHANGELOG, `Linger keeps your Mac active`, where Muninn's looks for
  `Muninn records calls`. The literal stays Linger's: Muninn's phrase, renamed, appears in no
  Linger changelog and would make that check vacuous.
- `scripts/release` is the same as Muninn's at `<SOURCE>` apart from the app's name, so the
  `--fast` path the four scenarios move to behaves as it does in Muninn.

No difference calls for a change in Linger's own terms (the spec's expected decision 4).

## Expected decisions (from the spec's Mandate)

- **2, an assertion only a real build gives.** Read before the change: c3 compares the local zip
  with the published fixture asset, d and d2 compare the uploaded asset with the local zip, and i
  checks the cask; none reads the built app's signature or contents. The suite run in Task 3 is
  the check. If one of them fails on the fast build, that assertion moves to scenario a, or that
  scenario stays on the real build, whichever keeps the assertion; the edit is committed, and the
  choice recorded here and in the PR, before the revert check.
- **3, the signing identity is unusable.** If scenario a cannot sign when the suite runs, the
  full run becomes a check by hand in the PR with its exact command, and the rest finishes.

## Task 1: Baseline timing

**Depends on:** none
**Files:** none changed.

- [x] Before any change to the suite, on the start point `927331edca76ad5e2417330b69f4b61c2fea3025`,
  run from the checkout root, outside the sandbox:
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer /usr/bin/time -p scripts/tests/test-release-dry-run`
- [x] Keep the result line and the `real` time for the PR: `1 of 471 cases failed`,
  `real 197.53`. The one failure is `a: the cask passes brew style`; see Decisions.

## Task 2: Port the guard and the four scenarios

**Depends on:** Task 1 (the baseline runs on the unchanged suite, and the suite is not edited
while it runs)
**Files:** `scripts/tests/test-release-dry-run`

Line numbers are the start point's. Edit by the quoted anchors, or bottom-up, since each edit
shifts the lines below it.

- [x] After `export PATH="$bin:$PATH"` (line 266), add `base_path="$PATH"`.
- [x] After the `$fast_build/xcodebuild` stub (`chmod +x "$fast_build/xcodebuild"`, line 302), add
  the `$fast_guard` folder and its `xcodebuild` stub exactly as in `<SOURCE>`: it answers
  `-version` with `Xcode stub`; on anything else it prints
  `xcodebuild guard: a --fast scenario reached a real build` to stderr, touches
  `"$STUB_DIR/real-build"` and exits 1.
- [x] Extend the comment above `new_scenario` as in `<SOURCE>`, and make the function's first line
  `if [[ "${2:-}" == "--fast" ]]; then PATH="$fast_guard:$base_path"; else PATH="$base_path"; fi`.
- [x] At the end of `run_release`, after the `scripts/release` call: if `"$STUB_DIR/real-build"`
  exists, remove it and
  `fail "$(basename "$dir"): a --fast scenario reached a real build"`.
- [x] `new_scenario resume`, `publish`, `incomplete` and `oldrelease` (lines 698, 740, 784, 1191)
  take `--fast`.
- [x] Prefix their eight `run_release` calls with `PATH="$fast_build:$PATH" `: c at lines 705,
  709, 720 and 735; d at 743 and 773; d2 at 794; i at 1203.
- [x] Check: `bash -n scripts/tests/test-release-dry-run`, then the parity check (Task 3's last
  step, against `<SOURCE>`) shows only the differences listed under Differences from Muninn.
- [x] Commit: `Run four release scenarios on the fast build behind a real-build guard`.

## Task 3: Suite run, revert check, parity and timing

**Depends on:** Task 1 (its baseline count and time), Task 2
**Files:** `scripts/tests/test-release-dry-run` only if expected decision 2 applies or a later
upstream change is ported; this plan for the record. Every such edit is committed before the
revert check.

- [x] Run the suite the same way as Task 1. Expect the same case count as the baseline (the guard
  adds no passing case; it only fails), no failure but the baseline's pre-existing
  `a: the cask passes brew style`, and a lower `real` time. Keep both. Result: `1 of 471 cases
  failed`, the one failure that pre-existing case, `real 146.18` (baseline `real 197.53`; user
  CPU 37.73 s against 89.67 s). Other repositories' release suites ran at the same time.
- [x] Revert check: drop the `PATH="$fast_build:$PATH" ` prefix from scenario d's first
  `run_release` (the one after `git push --quiet --force origin HEAD:main`), run the suite the
  same way, and see `FAIL publish: a --fast scenario reached a real build`. That line is the
  evidence: the run exits non-zero either way, since the baseline's brew style case fails too.
  The run stops early there, with no summary line: the guarded call creates no tag, so the
  scenario's `rev-parse` of the tag fails under `set -e`. Restore with
  `git checkout -- scripts/tests/test-release-dry-run` (the working tree held no other edit);
  `git status` is clean. Result: `FAIL publish: a --fast scenario reached a real build`, exit
  128, as predicted.
- [x] Parity, by content: in a Muninn clone, fetch, then compare Muninn's suite at the head of
  `origin/test/launch-recovery-probe` with Linger's after this change, with `Muninn`/`muninn`
  substituted by `Linger`/`linger`. The only differences may be the zap helper, the zap cases and
  scenario a's changelog phrase, as listed under Differences. If Muninn's suite changed after
  `<SOURCE>`, port the change, commit it, list it under Global Constraints, and repeat this task's
  suite run and revert check. Result: exactly the three listed hunks; Muninn's suite has no
  commit after `<SOURCE>`.

## Task 4: Finish

**Depends on:** Task 3
**Files:** this plan.

- [ ] The PR body gives the suite's result and `real` time before and after, with whether another
  release suite was running at the time; "Parked for you" names the cask template edit
  (Decision 1); and "Check by hand" gives the parity check against Muninn's `main`, to run from
  this repository's root once Muninn's PR merges and before this one does:

  ```
  curl -fsSL https://raw.githubusercontent.com/michaelrigart/muninn/main/scripts/tests/test-release-dry-run \
    | sed -e 's/Muninn/Linger/g' -e 's/muninn/linger/g' \
    | diff - scripts/tests/test-release-dry-run
  ```

  Expected: exactly three hunks, the zap helper, scenario a's changelog phrase and the zap cases.
- [x] Before opening the PR, re-read the next issue number; if it is not 8, correct the Status
  line.
- [x] In the final pre-merge commit, set
  `**Status:** Implemented (PR #<n>); completed, do not run again`, then run the pre-merge review
  on that head. If the PR opens with another number, correct it in a commit and review again.

## Decisions made without you

1. **The suite fails one case on Linger's `main` before any change.**
   - **What came up.** The baseline run fails `a: the cask passes brew style`: Homebrew's
     `Cask/ArrayAlphabetization` rule now asks for each element of the cask's
     `zap trash: [...]` array on its own line, and `scripts/linger.rb.template` line 23 puts both
     paths on one. Nothing in this change touches it; it fails the same way before and after.
     The spec's done-when 5 asks for each sibling's suite to pass.
   - **Options.** Fix the template here; stop the port until it is fixed; or port the change
     with the failure recorded and the fix parked.
   - **Taken.** Port with the failure recorded and the fix parked. The template lies outside this
     increment's May touch (`scripts/tests/test-release-dry-run` and `docs/superpowers/plans/`),
     which no decision widens. The acceptance for this port becomes: the same case count as the
     baseline and no failure but that one.
   - **Reverse.** A separate change that puts each zap path on its own line in
     `scripts/linger.rb.template`; then this suite passes in full, with no change here.
   - **Where it is parked.** The PR's "Parked for you" names that edit, and the report to
     Muninn's increment carries it, since the canonical spec's acceptance (the suite passing in
     each repository) waits on it for Linger.
2. **Who reviewed this plan.** The usual cross-model plan review was unavailable on 2026-12-06,
   so an independent model review stood in, cold. Its first two rounds asked for changes: the
   source named by its new commit id and checked by content, an upstream parity check before
   merge with its command, commit steps in Task 3, line-number notes, scenario a's changelog
   phrase as a difference, the finish task, and wording. Its third round approved, with one low
   finding, the parity command written out here, folded in after. Reverse by running the
   cross-model review on this plan once it is available.
