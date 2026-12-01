#if canImport(UIKit)
import XCTest
import Combine
@testable import ChartKit

@MainActor
final class MicrophoneMonitorTests: XCTestCase {
    func testCreatingMonitorDoesNotRequestAccessAndDenialReturnsToIdle() async {
        var requests = 0
        let monitor = MicrophoneMonitor {
            requests += 1
            return false
        }
        XCTAssertEqual(requests, 0)
        XCTAssertFalse(monitor.isRequested)
        let idle = expectation(description: "explicit request returned to idle")
        let observation = monitor.$isRequested.dropFirst().filter { !$0 }.sink { _ in idle.fulfill() }
        monitor.toggle()
        XCTAssertTrue(monitor.isRequested)
        await fulfillment(of: [idle], timeout: 3)
        XCTAssertEqual(requests, 1)
        XCTAssertNil(monitor.sample)
        observation.cancel()
    }

    func testImmediateExitNeverStartsThePermissionRequest() async {
        let stalePrompt = expectation(description: "requested consent after exit")
        stalePrompt.isInverted = true
        let monitor = MicrophoneMonitor {
            stalePrompt.fulfill()
            return false
        }
        monitor.toggle()
        monitor.stopMonitoring()
        await fulfillment(of: [stalePrompt], timeout: 0.1)
    }

    func testStoppingBeforePermissionResolvesRetiresRequest() async {
        let pending = expectation(description: "waiting for recording consent")
        var permission: CheckedContinuation<Bool, Never>?
        let monitor = MicrophoneMonitor {
            await withCheckedContinuation { continuation in
                permission = continuation
                pending.fulfill()
            }
        }
        monitor.toggle()
        await fulfillment(of: [pending], timeout: 3)
        monitor.stopMonitoring()
        let staleChange = expectation(description: "retired request published state")
        staleChange.isInverted = true
        let observation = monitor.objectWillChange.sink { staleChange.fulfill() }
        permission?.resume(returning: false)
        await fulfillment(of: [staleChange], timeout: 0.1)
        XCTAssertFalse(monitor.isRequested)
        XCTAssertNil(monitor.sample)
        observation.cancel()
    }
}
#endif
