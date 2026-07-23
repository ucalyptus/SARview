# Tests

Run these from the project root.

## Build

```sh
swift build
arch -arm64 swift test
```

Pass condition: the executable builds with no compiler errors and the COG-reader test passes. The explicit ARM prefix is needed only when the invoking terminal is running under Rosetta.

## Direct image open

```sh
swift run SARView
```

In the app, open a PNG or JPEG. Verify that it renders, scroll-wheel or pinch zoom works, and scrollbars pan the image.

## Sentinel-1 direct Zstandard COG reader

Use this local fixture if present:

```text
~/Downloads/sar_downtown_toronto/sentinel1d_2026-07-10_vv_full.tiff
```

Before opening it, capture its checksum and modification time:

```sh
shasum -a 256 ~/Downloads/sar_downtown_toronto/sentinel1d_2026-07-10_vv_full.tiff
stat -f '%m' ~/Downloads/sar_downtown_toronto/sentinel1d_2026-07-10_vv_full.tiff
```

Pass condition: the status identifies a `16-bit source overview` and `logarithmic display`; pan and magnification work; the same checksum and modification time remain afterwards. No converted image is created. The logarithmic stretch is for visualization only, not calibrated backscatter.

Verify the toolbar's **minus**, **plus**, percentage, and **Reset** controls alter the magnification deterministically. Gesture zoom is an additional convenience, not the only path.

## Failure behavior

Open a deliberately invalid TIFF copy. Do not move, delete, or modify the source fixture merely to test this case.

Pass condition: the app reports an unsupported raster or tile-decoding error; it does not crash or silently show an empty canvas.

## Latest-open behavior

Open a large COG TIFF, then immediately open a small PNG/JPEG.

Pass condition: only the second file's image, filename, status, and spinner state remain visible after both operations finish.
