# Progress

## 2026-07-22

- Created a macOS SwiftUI/AppKit executable package.
- Implemented file open and drag-and-drop for image files.
- Implemented a native pan/zoom canvas using `NSScrollView` magnification.
- Replaced the external renderer with a native C/libtiff reader linked to Zstandard. TIFFs are decoded from original 16-bit source tiles; the app selects an internal COG overview and creates only an in-memory logarithmic display surface.
- Added the Flavor Neo control documents and completed the worker-review phase.
- Verified `swift build` with Swift 6.3.3 / Xcode on Apple Silicon and ARM Homebrew libtiff 4.7.2.
- Verified `arch -arm64 swift test`: the downloaded Toronto Zstandard COG opens, yields a readable 16-bit single-band overview, decodes its source tiles, and contains non-zero values.
- Verified `arch -arm64 swift build -c release`.
- The earlier Flavor Neo verifier PASS covered the pre-libtiff implementation and is superseded by a pending final review of this direct decoder.

## Current phase

The app is running through `swift run SARView`. Capture a foreground SARView window after opening the downloaded Sentinel-1 TIFF; automated visual capture was inconclusive. A fresh Flavor Neo review remains pending.
