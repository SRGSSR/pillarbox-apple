//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct TimePropertiesTests {
    @Test
    func withoutTimeRange() {
        #expect(TimeProperties.timeRange(from: []) == nil)
    }

    @Test
    func timeRange() {
        #expect(TimeProperties.timeRange(from: [NSValue(timeRange: .oneSecond)]) == .oneSecond)
    }

    @Test
    func timeRanges() {
        #expect(TimeProperties.timeRange(from: [
            NSValue(timeRange: .init(start: .init(value: 1, timescale: 1), duration: .init(value: 3, timescale: 1))),
            NSValue(timeRange: .init(start: .init(value: 10, timescale: 1), duration: .init(value: 5, timescale: 1))),
        ]) == .init(start: .init(value: 1, timescale: 1), duration: .init(value: 14, timescale: 1)))
    }

    @Test
    func invalidTimeRange() {
        #expect(TimeProperties.timeRange(from: [NSValue(timeRange: .invalid)]) == .invalid)
    }

    @Test
    func seekableTimeRangeFallback() {
        #expect(TimeProperties.timeRange(
            loadedTimeRanges: [NSValue(timeRange: .oneSecond)],
            seekableTimeRanges: []
        ) == .zero)
    }

    @Test
    func bufferEmptyLoadedTimeRanges() {
        #expect(TimeProperties(
            loadedTimeRanges: [],
            seekableTimeRanges: [NSValue(timeRange: .oneSecond)],
            isPlaybackLikelyToKeepUp: true
        ).buffer == 0)
    }

    @Test
    func buffer() {
        #expect(TimeProperties(
            loadedTimeRanges: [NSValue(timeRange: .oneSecond)],
            seekableTimeRanges: [NSValue(timeRange: .oneSecond)],
            isPlaybackLikelyToKeepUp: true
        ).buffer == 1)
    }

    @Test
    func bufferClamped() {
        #expect(TimeProperties(
            loadedTimeRanges: [NSValue(timeRange: .twoSeconds)],
            seekableTimeRanges: [NSValue(timeRange: .oneSecond)],
            isPlaybackLikelyToKeepUp: true
        ).buffer == 1)
    }
}

private extension CMTimeRange {
    static let oneSecond = Self(start: .zero, duration: .init(value: 1, timescale: 1))
    static let twoSeconds = Self(start: .zero, duration: .init(value: 2, timescale: 1))
}
