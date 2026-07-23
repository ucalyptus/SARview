# ADR-001: Use native SwiftUI and AppKit

Status: Accepted

## Context

The target is a lightweight macOS application for inspecting local SAR imagery without the scope and startup cost of QGIS or SNAP.

## Decision

Use a Swift Package executable with SwiftUI for the shell and AppKit `NSScrollView` for high-quality pan and magnification.

## Consequences

- No third-party package dependency is required for the core UI.
- The first release is intentionally macOS-only.
- The app is a viewer; it does not claim SAR calibration or analysis capabilities.
