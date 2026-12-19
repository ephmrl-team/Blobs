# Blobs — reference notes

Optional detail behind [`AGENTS.md`](../AGENTS.md). Nothing here overrides the invariants there.

## Toolchain facts

- Swift package `Blobs`, Swift tools 6.0, Swift 5 language mode, platforms `.iOS(.v17)` and `.macOS(.v14)`.
- No external dependencies.
- Products: `Blobs` (SwiftUI view + platform representables, depends on `BlobsCore`) and `BlobsCore`
  (`CoreGraphics`/`Foundation` renderer, palette, spec, gaze math).
- `BlobsCore` is pure: no UIKit, AppKit, SwiftUI or Metal. `BlobRenderer.makeImage` and `draw` use only
  `CoreGraphics` and produce identical pixels on iOS and macOS.
- `Blobs` platform code: `#if canImport(UIKit)` (`BlobAvatarRepresentable`, `BlobAvatarUIView`,
  `BlobTouchRecognizer`, `BlobTouchTracker`) and `#if canImport(AppKit)` (`BlobAvatarRepresentable`,
  `BlobAvatarNSView`, `BlobPointerTracker`).

## Commands

```bash
swift build
swift test
./Scripts/verify.sh

# iOS generic build
xcodebuild -scheme Blobs -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

## Layout

- `Sources/BlobsCore/` — `BlobSpec`, `BlobConfig`, `BlobShape`, `BlobPalette`, `BlobPath`, `BlobColor`,
  `BlobGradientDrawing`, `BlobRenderState`, `BlobRenderer`, `BlobEyeRenderer`, `BlobGazeMath`.
- `Sources/Blobs/` — `BlobAvatar` SwiftUI view, `BlobImageCache`, platform animated views and pointer/touch
  trackers, `BlobExports` (`@_exported import BlobsCore`).
- `Tests/BlobsCoreTests/` — Swift Testing suites for gaze math, golden specs and renderer output.

## Testing notes

- Unit tests are deterministic and fast, with no network and no real clock or randomness. The golden vectors in
  `BlobSpecGoldenTests` come from the original HTML engine.
- Platform view code is compiled by the macOS and iOS builds; verify animation parity manually on a Mac and an
  iPhone when changing tracking, display-link or drawing code.
- Coverage target for new core logic: ≥ 80 %.

## Commit messages

Single-line subject, English, imperative mood, capitalized first word (`Add`, `Fix`, `Show`, `Split`,
`Remove`…), ≤ 72 characters, no trailing period, no Conventional Commits prefixes, no ticket numbers. Use the
body (blank line, wrapped at 72 columns, bullets with `-`) only for the reason behind a non-obvious change,
verification commands, before/after numbers, or what was not verified.

## Dependencies and history

- Prefer the platform SDK. A new package needs maintainer approval, a version range, a GPLv3-compatible license
  and a note about the data it can access.
- Do not commit `.build/`, `build/`, `DerivedData/`, `*.xcuserstate`, `xcuserdata/`, `*.xcresult` or signing
  material. Commit `Package.resolved` when it changes.
- `README.md` is the user-facing setup and limitations reference; update it when behavior changes.
