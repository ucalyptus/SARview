# TODO

## Now

- [x] Compile SARView with Swift 6.
- [ ] Launch it and exercise the native image path.
- [ ] Exercise direct Zstandard COG decoding with the downloaded Sentinel-1 VV TIFF.
- [ ] Verify source checksum/mtime preservation and latest-open behavior.
- [ ] Define a cancellation and memory policy for on-demand COG tile rendering.
- [ ] Preserve raw overview values for pixel inspection, separately from the display stretch.

## Next

- [x] Add a visible zoom percentage and reset-to-full-scene control.
- [ ] Add source-image metadata, source checksum, and selected overview in the sidebar.
- [ ] Add a file-recent list after the resource/cancellation path is verified.

## Later

- [ ] Implement viewport-driven overview/tile selection for full-resolution zoom.
- [ ] Apply Sentinel-1 calibration LUTs with explicit sigma0/beta0/gamma0 provenance.
- [ ] Add VV/VH composition and controlled histogram stretching.
- [ ] Package a signed and notarized `.app`.
