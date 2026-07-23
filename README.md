# SARView

A lightweight native macOS viewer for SAR imagery.

## What it does

- Opens PNG and JPEG files through macOS ImageIO.
- Smooth pan and pinch/scroll zoom with an AppKit canvas.
- Opens Sentinel-1 Zstandard COG TIFFs directly through libtiff. The source stays 16-bit and unmodified; SARView selects an embedded COG overview for screen performance and applies an in-memory logarithmic view transform only to create the display pixels.

## Run

```sh
cd ~/hustles/SARview
swift run SARView
```

Use **Open SAR image** or drag a file into the window. For a Sentinel-1 product, open a measurement TIFF inside its extracted `.SAFE` folder.

## Boundaries

SARView is a viewer with a scientific raster path, not a processing suite. It decodes and stretches original 16-bit TIFF values, but does not yet apply Sentinel-1 calibration LUTs, terrain correction, geocoding, or InSAR analysis. The display stretch is explicitly non-destructive and must not be treated as calibrated backscatter.

## Development dependency

The direct Zstandard TIFF reader links against the native ARM Homebrew `libtiff` installation. Install it once with `arch -arm64 /opt/homebrew/bin/brew install libtiff`. Packaging a self-contained signed app remains an open release task.
