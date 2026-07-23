# Deploy

## Development launch

```sh
cd ~/hustles/SARview
swift run SARView
```

## Release build

```sh
swift build -c release
swift build -c release --show-bin-path
```

Use the printed bin path to locate `SARView`; do not assume a fixed SwiftPM build-directory layout.

## Before distribution

1. Run every applicable check in `TESTS.md`.
2. Confirm `OPEN_QUESTIONS.md` has no unacknowledged release blocker.
3. Verify the native libtiff/Zstandard linkage on the target architecture.
4. Establish a resource/cancellation policy for large COG tile rendering and decide how libtiff will be bundled for distribution.
5. Package, sign, and notarize a `.app` only after deciding the distribution model. Those steps are intentionally not automated yet.
