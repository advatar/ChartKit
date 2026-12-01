# ChartKit status

## Sound chart lifecycle (#16)

Make chart construction passive, require explicit metering, and retire pending consent and active recording when the detail view disappears.

## Swift 6 PortableHealthKit dependency

- [x] [#15](https://github.com/advatar/ChartKit/issues/15) Make sample datasets immutable and their value models Sendable.
- [x] Express main-actor isolation on SwiftUI accessibility conformances and descriptor construction; require Swift 6.2 for isolated conformances.
- [x] All 3 native tests pass with forced Swift 6 and the unsigned iOS Simulator package build succeeds. Deployment targets remain iOS 16 and macOS 13.
- [x] Deliver the validated revision for PortableHealthKit's remote dependency pin.
