//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct CMTimeRangeTests {
    @Test
    func empty() {
        #expect(CMTimeRange.flatten([]).isEmpty)
    }

    @Test
    func noOverlap() {
        let timeRanges: [CMTimeRange] = [
            .init(start: .init(value: 1, timescale: 1), end: .init(value: 10, timescale: 1)),
            .init(start: .init(value: 20, timescale: 1), end: .init(value: 30, timescale: 1)),
        ]
        #expect(CMTimeRange.flatten(timeRanges) == timeRanges)
    }

    @Test
    func overlap() {
        let timeRanges: [CMTimeRange] = [
            .init(start: .init(value: 1, timescale: 1), end: .init(value: 10, timescale: 1)),
            .init(start: .init(value: 5, timescale: 1), end: .init(value: 30, timescale: 1)),
        ]
        #expect(CMTimeRange.flatten(timeRanges) == [
            .init(start: .init(value: 1, timescale: 1), end: .init(value: 30, timescale: 1))
        ])
    }

    @Test
    func contained() {
        let timeRanges: [CMTimeRange] = [
            .init(start: .init(value: 1, timescale: 1), end: .init(value: 10, timescale: 1)),
            .init(start: .init(value: 2, timescale: 1), end: .init(value: 8, timescale: 1)),
        ]
        #expect(CMTimeRange.flatten(timeRanges) == [
            .init(start: .init(value: 1, timescale: 1), end: .init(value: 10, timescale: 1))
        ])
    }
}
