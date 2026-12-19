# AGENTS.md — Blobs

Rules for agents working here — hard rules unless marked "prefer". Deeper notes live in `docs/` (`docs/reference.md`):

## Where to look first

`docs/reference.md` (toolchain, commands, layout) · `docs/platforms.md` (iOS/macOS parity)
`docs/security.md` (logging, untrusted input, no secrets)

## Project

- Swift package `Blobs`, products `Blobs` (UI) and `BlobsCore` (pure renderer), platforms iOS 17+ and macOS 14+.
- No external dependencies. `BlobsCore` imports only `CoreGraphics` and `Foundation`; never add UIKit/AppKit there.
- Swift 5 language mode on a Swift 6 toolchain. Keep `BlobsCore` deterministic: same seed always renders the same avatar.
- `Blobs` is a SwiftUI view (`BlobAvatar`) over CoreGraphics images; animated avatars use `UIViewRepresentable` on iOS
  and `NSViewRepresentable` on macOS. Platform-specific code lives behind `#if canImport(UIKit)` /
  `#if canImport(AppKit)`.
- Static avatars work identically on both platforms. Animated avatars must keep iOS/macOS parity: blink, autonomous
  gaze, breathing, pointer/finger tracking and Reduce Motion (no idle animation, tracking stays active).
- Scripts live in `Scripts/` only; artefacts go to `build/`. No Homebrew on this legacy Intel Mac: use installed tools
  or official upstream tarballs unpacked outside the repository.

## Code style

- One primary type per file, named after the file. Core rendering in `Sources/BlobsCore/`, platform UI in
  `Sources/Blobs/`, tests in `Tests/BlobsCoreTests/`.
- Limits: file ≤ 250 lines (soft 150), type ≤ 200, function ≤ 40 (soft 25), `body` ≤ 50 (soft 30),
  parameters ≤ 6 (soft 4), nesting ≤ 4. Extract a helper instead of growing a file.
- 4-space indent, ≤ 120 columns, no trailing whitespace. `private` by default, `let` over `var`,
  early `guard` exits, no commented-out code except deliberately parked feature stubs.
- No `print(`, no `NSLog(`. No `!`, `try!`, `as!`, `fatalError` outside tests and previews.
- User-facing strings stay in host apps (`Localizable.xcstrings`); this package renders graphics, not text.
- Keep public API minimal: expose only what host apps need; everything else stays internal/private.

## Security

- Never log, print or paste secrets, seeds, usernames or rendered images. Do not add networking or file writes.
- Treat seeds and image sizes as untrusted input: bound sizes, never force-unwrap, and keep the renderer deterministic.
- No new permissions, SDKs, endpoints or entitlements. No weakening of sandbox or Keychain rules in host apps.

## Scope and tests

- Touch only the files the task needs. No drive-by refactors, renames or reformatting.
- Add tests only when asked or for a bug fix (bug fixes ship a regression test); unit tests use Swift Testing in
  `Tests/BlobsCoreTests/`.
- Never change deployment targets, Swift version or platform support unless asked.

## Git

- **Run `git commit` or `git push` only when the maintainer explicitly asks in the current task.** Never
  `git push --force`, rewrite history or discard work you did not create.

## Autonomous pipeline — run it yourself on every task

1. Read the `docs/*.md` above, then the target files. Edit only what the task needs.
2. Run `./Scripts/verify.sh` (AGENTS.md length, file sizes, security audit, swiftformat, `swiftlint --strict`,
   macOS build/tests, iOS generic build) and fix every failure until it exits 0.
3. Report changed files, each command result, what was not verified and whether `README.md` changed.

**No iOS Simulator locally, ever.** Builds use `-destination 'generic/platform=iOS'`; macOS builds/tests use
`platform=macOS`. CI may run tests on a simulator when needed.
