# Open Questions

1. Should distribution bundle libtiff/Zstandard, or should a signed `.app` declare a managed system dependency?
2. Is a packaged `.app` sufficient, or should the project be notarized and distributed outside the developer machine?
3. Which scientific controls belong in the first release: calibration LUT application, VV/VH composite, pixel-value readout, geolocation, or crop export?
4. What tile-cache memory budget and cancellation policy should govern high-resolution viewport rendering?
5. Should full-resolution zoom be implemented through on-demand COG tile selection before introducing export or analysis tools?
6. What provenance record (source checksum, IFD, stretch parameters, calibration state) should accompany every future export?

Do not resolve these by assumption. Record an ADR before changing the corresponding boundary.
