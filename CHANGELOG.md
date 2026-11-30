# Changelog

All notable changes to Linger are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Versions are release times,
`YYYYMMDD-HHMM` in the maintainer's local time: a version says when a release was made, not
whether it is compatible with the one before. Each section says what changed.

## [Unreleased]

## [20261130-1218] - 2026-11-30

### Fixed

- Linger's memory use no longer grows steadily while it runs. Once Settings had been opened, it
  redrew its windows every five seconds, even while they were closed, and each redraw left a
  little memory behind. It now redraws only when something changes.
- While a switch to light or dark is due, Settings says so under "Next step-aside". It showed
  the current time there.

## [20261101-2151] - 2026-11-01

### Added

- Linger keeps your Mac active while you're away.
- Linger steps aside while macOS switches between light and dark appearance, so the change is
  not held back.
- Pause Linger for a while from the menu bar, and resume it at any time.
- Linger stops when the screen is locked and carries on when you unlock it.
- Linger can start when you log in.
- A Settings window to adjust Linger, with the version shown under About.
- Install with Homebrew: `brew install --cask michaelrigart/tap/linger`.
- Releases are signed, so the Accessibility permission you give Linger survives updates.

[Unreleased]: https://github.com/michaelrigart/linger/compare/20261130-1218...HEAD
[20261130-1218]: https://github.com/michaelrigart/linger/compare/20261101-2151...20261130-1218
[20261101-2151]: https://github.com/michaelrigart/linger/releases/tag/20261101-2151
