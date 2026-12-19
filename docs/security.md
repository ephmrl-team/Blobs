# Security

Blobs is a rendering package with no network, storage, permissions or secrets. Keep it that way.

## Data handling

- Never log, print or paste seeds, usernames, rendered images or host-app data. No `print(`, no `NSLog(`;
  `Scripts/security-audit.sh` fails on both.
- No networking, no file writes, no Keychain access and no environment reads in this package.
- Seeds are untrusted input: hash them deterministically (FNV-1a), never use them as paths or URLs, and bound
  rendered pixel sizes (`BlobImageCache` caps its cache; callers pass the avatar size).
- Do not force-unwrap, force-cast or `try!` in library code; typed failures or graceful fallbacks only.

## Platform boundaries

- `BlobsCore` must stay free of UIKit/AppKit/SwiftUI so it can be reused in extensions and tests.
- Platform code runs inside the host app's sandbox. Do not add permissions, entitlements, SDKs or endpoints.
- Respect Reduce Motion and Reduce Transparency behavior expected by the host app; never start an animation
  when Reduce Motion is enabled.

## Logging

- This package does not log. If a host app needs diagnostics, use its `os.Logger` in the host app, not here.
