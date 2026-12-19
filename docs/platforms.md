# Platforms

Blobs renders the same avatar on iOS 17+ and macOS 14+.

## Shared core

`BlobsCore` draws with `CoreGraphics` into a `CGImage` (or a `CGContext` during animation). Both platforms share
the seed hash, Mulberry32 PRNG, OKLCh/HSL palette, nine cubic-Bezier silhouettes and gaze math. `BlobRenderer`
flips the bitmap context once (`translateBy` + `scaleBy(y: -1)`) so drawing coordinates are top-left on both
platforms.

## Static avatars

`BlobAvatar(seed:size:)` resolves a cached `CGImage` through `BlobImageCache` and shows it with SwiftUI
`Image(decorative:scale:orientation:)`. This path is identical on iOS and macOS.

## Animated avatars

`BlobAvatar(seed:size:animated: true)` uses:

- **iOS**: `BlobAvatarUIView` (`UIView` + `CADisplayLink`) and `BlobTouchTracker`/`BlobTouchRecognizer`
  (a gesture recognizer on the host window).
- **macOS**: `BlobAvatarNSView` (`NSView` with `isFlipped`, `CADisplayLink` from `NSView.displayLink`) and
  `BlobPointerTracker` (local + global `NSEvent` monitors). The view is top-left flipped so drawing and gaze
  match iOS.

Both implementations run the same state machine: autonomous blink/gaze/breath when Reduce Motion is off, smooth
gaze toward the active touch/pointer, and static gaze plus tracking only when Reduce Motion is on. The display
link stops when the view leaves its window or Reduce Motion has no pointer to follow.
