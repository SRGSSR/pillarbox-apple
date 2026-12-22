//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import Testing

/// A test suite checking Commanders Act hits.
///
/// Hits are captured globally. Suites conforming to this protocol must therefore be `.serialized`, and require the
/// `.analytics` trait.
protocol CommandersActTestSuite {}

extension CommandersActTestSuite {
    /// Expects hits emitted by Commanders Act and matches them against expectations.
    func expectAtLeastHits(
        _ expectations: CommandersActHitExpectation...,
        timeout: Duration = .seconds(20),
        isolation: isolated (any Actor)? = #isolation,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await AnalyticsListener.captureCommandersActHits { publisher in
            await expectAtLeastPublished(
                values: expectations,
                from: publisher,
                to: CommandersActHitExpectation.match,
                timeout: timeout,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }

    /// Expects no hits emitted by Commanders Act during some time interval.
    func expectNoHits(
        during interval: Duration,
        isolation: isolated (any Actor)? = #isolation,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await AnalyticsListener.captureCommandersActHits { publisher in
            await expectNothingPublished(
                from: publisher,
                during: interval,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }
}
