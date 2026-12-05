# One real build in the release dry-run suite (Linger port) Implementation Plan

**Status:** In progress — PR #8

**Goal:** Linger's `scripts/tests/test-release-dry-run` runs scenarios c, d, d2 and i on the fast
stub build instead of a real signed build, behind a guard that fails the suite when a `--fast`
scenario reaches a real build, so scenario a is the suite's one real signed build.

**Architecture:** No design of its own. Muninn's change to the same suite is ported line for line:
a guard `xcodebuild` on `PATH` for every `--fast` scenario, a check in `run_release` for the
guard's marker, and the four scenarios switched to `--fast` with the `$fast_build` prefix on each
of their eight `run_release` calls. `scripts/release` is not changed.

**Tech Stack:** Bash.

**Spec (canonical):** Muninn's
[`docs/superpowers/specs/2026-12-05-deletion-path-tests-design.md`](https://github.com/michaelrigart/muninn/blob/test/launch-recovery-probe/docs/superpowers/specs/2026-12-05-deletion-path-tests-design.md)
(the same path on Muninn's `main` once its PR #9 merges), signed at
`bde820fac287a5951ad72f35161f04742af6724e`. This plan is its increment I3 and covers its sections
4 ("The release dry-run suite") and 5 ("The ports"). Its Mandate allows this increment to touch
`scripts/tests/test-release-dry-run` and `docs/superpowers/plans/` only.

## Global Constraints

- **Source:** Muninn's commit `8c48a0cc4cbee60e30f5369ace427ff601eb8601` ("Run four release
  scenarios on the fast build behind a real-build guard"), `scripts/tests/test-release-dry-run`
  only. Every `<SOURCE>` below means that commit. Before the pre-merge review, any later commit to
  that file on Muninn's branch `test/launch-recovery-probe` is ported too, and listed here.
- Only `scripts/tests/test-release-dry-run` and this plan change. No CHANGELOG entry: nothing a
  user sees changes.
- The suite runs outside any agent sandbox, with
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer`: scenario a signs with the keychain.
- No edit to the suite while a run of it is in progress: bash reads a running script as it goes,
  and every scenario snapshots the working tree.

## Differences from Muninn

Recon diffed Linger's suite against Muninn's at `<SOURCE>~1`.

- Around the stubs (`$bin`, `$nosec`, `$fast_build`), `new_scenario`, `run_release` and scenarios
  c, d, d2 and i the two files are the same except for the app's name: `Linger` and `linger` in
  the stub build's app path, asset names, cask path and tap commit message where Muninn has
  `Muninn` and `muninn`. The ported lines name no app, so they apply unchanged.
- Linger's suite has no zap-stanza checks (`zap_is_settings_only` and its four cases in scenario
  a), so its line numbers run about 19 lower than Muninn's. Scenario a is untouched by this
  change either way.
- `scripts/release` is the same as Muninn's at `<SOURCE>` apart from the app's name, so the
  `--fast` path the four scenarios move to behaves as it does in Muninn.

No difference calls for a change in Linger's own terms (the spec's expected decision 4).

## Expected decisions (from the spec's Mandate)

- **2, an assertion only a real build gives.** Read before the change: c3 compares the local zip
  with the published fixture asset, d and d2 compare the uploaded asset with the local zip, and i
  checks the cask; none reads the built app's signature or contents. The suite run in Task 3 is
  the check. If one of them fails on the fast build, that assertion moves to scenario a, or that
  scenario stays on the real build, whichever keeps the assertion; the choice is recorded here
  and in the PR.
- **3, the signing identity is unusable.** If scenario a cannot sign when the suite runs, the
  full run becomes a check by hand in the PR with its exact command, and the rest finishes.

## Task 1: Baseline timing

**Depends on:** none
**Files:** none changed.

- [ ] Before any change to the suite, on the start point `927331edca76ad5e2417330b69f4b61c2fea3025`,
  run from the checkout root, outside the sandbox:
  `DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer /usr/bin/time -p scripts/tests/test-release-dry-run`
- [ ] Keep the result line (`<n> of <n> cases passed`) and the `real` time for the PR.

## Task 2: Port the guard and the four scenarios

**Depends on:** Task 1 (the baseline runs on the unchanged suite, and the suite is not edited
while it runs)
**Files:** `scripts/tests/test-release-dry-run`

- [ ] After `export PATH="$bin:$PATH"` (line 266), add `base_path="$PATH"`.
- [ ] After the `$fast_build/xcodebuild` stub (`chmod +x "$fast_build/xcodebuild"`, line 302), add
  the `$fast_guard` folder and its `xcodebuild` stub exactly as in `<SOURCE>`: it answers
  `-version` with `Xcode stub`; on anything else it prints
  `xcodebuild guard: a --fast scenario reached a real build` to stderr, touches
  `"$STUB_DIR/real-build"` and exits 1.
- [ ] Extend the comment above `new_scenario` as in `<SOURCE>`, and make the function's first line
  `if [[ "${2:-}" == "--fast" ]]; then PATH="$fast_guard:$base_path"; else PATH="$base_path"; fi`.
- [ ] At the end of `run_release`, after the `scripts/release` call: if `"$STUB_DIR/real-build"`
  exists, remove it and
  `fail "$(basename "$dir"): a --fast scenario reached a real build"`.
- [ ] `new_scenario resume`, `publish`, `incomplete` and `oldrelease` (lines 698, 740, 784, 1191)
  take `--fast`.
- [ ] Prefix their eight `run_release` calls with `PATH="$fast_build:$PATH" `: c at lines 705,
  709, 720 and 735; d at 743 and 773; d2 at 794; i at 1203.
- [ ] Check: `bash -n scripts/tests/test-release-dry-run`, then compare the change with
  `<SOURCE>`'s: `git diff -U0` of this file against `git show <SOURCE>`'s hunks shows the same
  added and changed lines, line numbers aside.
- [ ] Commit: `Run four release scenarios on the fast build behind a real-build guard`.

## Task 3: Suite run, revert check and timing

**Depends on:** Task 2
**Files:** none changed (the revert check is restored before anything is committed).

- [ ] Run the suite the same way as Task 1. Expect `<n> of <n> cases passed` with the same `<n>`
  as the baseline (the guard adds no passing case; it only fails), no `xcodebuild guard` line in
  the output, and a lower `real` time. Keep both.
- [ ] Revert check: drop the `PATH="$fast_build:$PATH" ` prefix from scenario d's first
  `run_release` (line 743 before the change, the one after `git push --quiet --force origin
  HEAD:main`), run the suite the same way, and see
  `FAIL publish: a --fast scenario reached a real build` and a non-zero exit. Restore the prefix
  with `git checkout -- scripts/tests/test-release-dry-run`; `git status` is clean.
- [ ] Check Muninn's branch for later commits to its suite after `<SOURCE>`; port any found, list
  them under Global Constraints, and repeat this task's suite run.

## Decisions made without you

None yet.
