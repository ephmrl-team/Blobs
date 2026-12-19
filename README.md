# Blobs

Deterministic, seed-generated blob avatars for Bloom (iOS 17+ and macOS 14+, SwiftUI + CoreGraphics).

The avatar spec, palette, presets, silhouettes and renderer are a 1:1 port of the Bloom avatar engine:
FNV-1a seed hash, Mulberry32 PRNG, OKLCh/HSL color math and nine cubic-Bezier silhouettes. The same seed
always produces the same avatar, including its resting eye direction.

## Usage

```swift
import Blobs

// Static avatar (lists, previews, blurred backdrops)
BlobAvatar(seed: username, size: 56)

// Focused avatar: blinks, looks around, breathes and follows the pointer anywhere on screen.
// Respects Reduce Motion: no idle animation, pointer tracking stays active.
BlobAvatar(seed: username, size: 120, animated: true)
```

`size: nil` fills the proposed square via `GeometryReader`. `container` accepts `.circle`, `.squircle` or
`.rectangle` (Bloom uses `.circle` for round avatars and `.rectangle` for square ones).

The core target `BlobsCore` has no UIKit/AppKit dependency and exposes `BlobSpec`, `BlobConfig`, `BlobRenderer`
and `BlobGazeMath` for custom rendering or tests. On iOS animated avatars use `UIViewRepresentable`/`CADisplayLink`
and touch tracking; on macOS the same behavior uses `NSViewRepresentable`/`CADisplayLink` and pointer tracking.

## Requirements

- Xcode 26+ (Swift 6 toolchain, Swift 5 language mode)
- iOS 17+ or macOS 14+
- No external dependencies; no iOS Simulator locally (builds use `-destination 'generic/platform=iOS'`)

## Checks and tests

```bash
./Scripts/verify.sh
swift test
```

`verify.sh` checks AGENTS.md length, file sizes, security audit, SwiftFormat, SwiftLint, macOS build/tests and the
iOS generic build. Golden vectors in `BlobsCoreTests` are generated from the original HTML engine.

## Docs

- [AGENTS.md](AGENTS.md) — rules for agents working here.
- [docs/reference.md](docs/reference.md) — toolchain, commands, layout.
- [docs/platforms.md](docs/platforms.md) — iOS/macOS parity and animation internals.
- [docs/security.md](docs/security.md) — logging, untrusted input, platform boundaries.

## License

MIT. See [LICENSE](LICENSE).
