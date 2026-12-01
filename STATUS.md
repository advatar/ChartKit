# ChartKit status

## Sound chart lifecycle (#16)

Chart previews are passive. Metering requires an explicit action and stops on dismissal or background. The immediate-exit case reproduced a permission request after cancellation and passed with the guard in place. Six Mac Catalyst cases passed and the iOS simulator XCTest bundle linked.

## Swift 6 PortableHealthKit dependency

- [x] [#15](https://github.com/advatar/ChartKit/issues/15) Make sample datasets immutable and their value models Sendable.
- [x] Express main-actor isolation on SwiftUI accessibility conformances and descriptor construction; require Swift 6.2 for isolated conformances.
- [x] All 3 native tests pass with forced Swift 6 and the unsigned iOS Simulator package build succeeds. Deployment targets remain iOS 16 and macOS 13.
- [x] Deliver the validated revision for PortableHealthKit's remote dependency pin.
