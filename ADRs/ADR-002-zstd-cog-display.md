# ADR-002: Decode Sentinel-1 COG TIFFs through libtiff

Status: Accepted

## Context

The downloaded Sentinel-1 COG SAFE measurement TIFFs use Zstandard compression. macOS Preview/ImageIO does not open them directly on this machine, and an external JPEG conversion cannot meet a professional data-path requirement.

## Decision

Route TIFF files through a native C wrapper around ARM Homebrew libtiff 4.7.2, which links Zstandard. Decode source tiles as 16-bit values and select an internal COG overview for the screen. Apply a 1st–99.5th-percentile logarithmic mapping only in memory to the display surface. PNG and JPEG retain the normal ImageIO path.

## Consequences

- Source TIFFs remain unchanged.
- The direct reader keeps original 16-bit samples in memory while rendering; no JPEG or converted TIFF is created.
- The display output is a visualization, not a calibration result. Any analytical operation must use the original raster samples and record its algorithm and parameters.
- The libtiff path is currently a development-machine linkage to `/opt/homebrew/opt/libtiff`; portable packaging remains open.
