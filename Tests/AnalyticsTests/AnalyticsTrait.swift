//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os
import PillarboxAnalytics
import PillarboxExpectations
import Testing

private final class TestDataSource: AnalyticsDataSource, Sendable {
    var comScoreGlobals: ComScoreGlobals {
        .init(consent: .unknown, labels: [:])
    }

    var commandersActGlobals: CommandersActGlobals {
        .init(consentServices: ["service1", "service2", "service3"], profileIdentifier: "profile", labels: [:])
    }
}

/// A trait ensuring that analytics and the associated listener are started before running a test.
struct AnalyticsTrait: SuiteTrait, TestTrait, TestScoping {
    private static let dataSource = TestDataSource()

    let isRecursive = true

    @MainActor
    private static func start() async {
        // Fails when already started, which can be safely ignored.
        try? Analytics.shared.start(
            with: .init(vendor: .SRG, sourceKey: .development, appSiteName: "site", platformIdentifier: "platform"),
            dataSource: dataSource
        )
        let isStarted = OSAllocatedUnfairLock(initialState: false)
        AnalyticsListener.start {
            isStarted.withLock { $0 = true }
        }
        await expectEventually(isStarted.withLock(\.self), equals: true)
    }

    func provideScope(
        for test: Test,
        testCase: Test.Case?,
        performing function: @Sendable () async throws -> Void
    ) async throws {
        if testCase != nil {
            await Self.start()
        }
        try await function()
    }
}

extension Trait where Self == AnalyticsTrait {
    static var analytics: Self {
        Self()
    }
}
