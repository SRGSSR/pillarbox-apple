//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import PillarboxExpectations
import Testing

struct StopwatchTests {
    @Test
    func creation() async throws {
        let stopwatch = Stopwatch()
        try await Task.sleep(for: .milliseconds(500))
        #expect(stopwatch.timeInterval() == 0)
    }

    @Test
    func start() async throws {
        let stopwatch = Stopwatch()
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(500))
        expectClose(stopwatch.timeInterval(), to: 0.5, within: 0.1)
    }

    @Test
    func startAndStop() async throws {
        let stopwatch = Stopwatch()
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        stopwatch.stop()
        try await Task.sleep(for: .milliseconds(200))
        expectClose(stopwatch.timeInterval(), to: 0.2, within: 0.1)
    }

    @Test
    func stopWithoutStart() async throws {
        let stopwatch = Stopwatch()
        stopwatch.stop()
        try await Task.sleep(for: .milliseconds(200))
        expectClose(stopwatch.timeInterval(), to: 0, within: 0.1)
    }

    @Test
    func reset() async throws {
        let stopwatch = Stopwatch()
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        stopwatch.reset()
        try await Task.sleep(for: .milliseconds(100))
        #expect(stopwatch.timeInterval() == 0)
    }

    @Test
    func multipleStarts() async throws {
        let stopwatch = Stopwatch()
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        expectClose(stopwatch.timeInterval(), to: 0.4, within: 0.1)
    }

    @Test
    func accumulation() async throws {
        let stopwatch = Stopwatch()
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        stopwatch.stop()
        try await Task.sleep(for: .milliseconds(200))
        stopwatch.start()
        try await Task.sleep(for: .milliseconds(200))
        expectClose(stopwatch.timeInterval(), to: 0.4, within: 0.1)
    }
}
