# Blobs

Deterministic, seed-generated blob avatars for Bloom (iOS 17+, SwiftUI + CoreGraphics).

The avatar spec, palette, presets, silhouettes and renderer are a 1:1 port of the Bloom avatar engine:
FNV-1a seed hash, Mulberry32 PRNG, OKLCh/HSL color math and nine cubic-Bezier silhouettes. The same seed
always produces the same avatar, including its resting eye direction.

## Usage

```swift
import Blobs

// Static avatar (lists, previews, blurred backdrops)
BlobAvatar(seed: username, size: 56)

// Focused avatar: blinks, looks around, breathes and follows a finger anywhere on screen.
// Respects Reduce Motion: no idle animation, finger tracking stays active.
BlobAvatar(seed: username, size: 120, animated: true)
```

`size: nil` fills the proposed square via `GeometryReader`. `container` accepts `.circle`, `.squircle` or
`.rectangle` (Bloom uses `.circle` for round avatars and `.rectangle` for square ones).

The core target `BlobsCore` has no UIKit dependency and exposes `BlobSpec`, `BlobConfig`, `BlobRenderer`
and `BlobGazeMath` for custom rendering or tests.

## Tests

```bash
swift test
```

Golden vectors in `BlobsCoreTests` are generated from the original HTML engine.

## License

MIT. See [LICENSE](LICENSE).
