//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxMonitoring

import PillarboxExpectations
import Testing

/// A test suite checking metric hits.
///
/// Hits are captured globally. Suites conforming to this protocol must therefore be `.serialized`.
protocol MonitoringTestSuite {}

extension MonitoringTestSuite {
    /// Expects metric hits and matches them against expectations.
    func expectAtLeastHits(
        _ expectations: any MetricHitExpectation...,
        timeout: Duration = .seconds(20),
        isolation: isolated (any Actor)? = #isolation,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await MetricHitListener.captureMetricHits { publisher in
            await expectAtLeastPublished(
                values: expectations,
                from: publisher,
                to: match(payload:with:),
                timeout: timeout,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }

    /// Expects no metric hits during some time interval.
    func expectNoHits(
        during interval: Duration,
        isolation: isolated (any Actor)? = #isolation,
        sourceLocation: SourceLocation = #_sourceLocation,
        while executing: () async -> Void = {}
    ) async {
        await MetricHitListener.captureMetricHits { publisher in
            await expectNothingPublished(
                from: publisher,
                during: interval,
                sourceLocation: sourceLocation,
                while: executing
            )
        }
    }
}
