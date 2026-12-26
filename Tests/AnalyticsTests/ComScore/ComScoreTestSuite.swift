//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import Testing

/// A test suite checking comScore hits.
///
/// Hits are captured globally. Suites conforming to this protocol must therefore be `.serialized`, and require the
/// `.analytics` trait.
protocol ComScoreTestSuite {}

extension ComScoreTestSuite {
    /// Collects hits emitted by comScore during some time interval and matches them against expectations.
    ///
    /// A network connection is required by the comScore SDK to properly emit hits.
    nonisolated(nonsending) func expectHits(
        _ expectations: ComScoreHitExpectation...,
        during interval: Duration,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await AnalyticsListener.captureComScoreHits { publisher in
            await expectPublished(
                values: expectations,
                from: publisher,
                to: ComScoreHitExpectation.match,
                during: interval,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }

    /// Expects hits emitted by comScore and matches them against expectations.
    ///
    /// A network connection is required by the comScore SDK to properly emit hits.
    nonisolated(nonsending) func expectAtLeastHits(
        _ expectations: ComScoreHitExpectation...,
        timeout: Duration = .seconds(20),
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await AnalyticsListener.captureComScoreHits { publisher in
            await expectAtLeastPublished(
                values: expectations,
                from: publisher,
                to: ComScoreHitExpectation.match,
                timeout: timeout,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }

    /// Expects no hits emitted by comScore during some time interval.
    ///
    /// A network connection is required by the comScore SDK to properly emit hits.
    nonisolated(nonsending) func expectNoHits(
        during interval: Duration,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await AnalyticsListener.captureComScoreHits { publisher in
            await expectNothingPublished(
                from: publisher,
                during: interval,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }
}
