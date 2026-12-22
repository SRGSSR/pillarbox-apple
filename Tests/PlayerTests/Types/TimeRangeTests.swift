//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct TimeRangeTests {
    @Test
    func invalidTimeRange() {
        let timeRange = TimeRange(kind: .blocked, start: .init(value: 10, timescale: 1), end: .init(value: 5, timescale: 1))
        #expect(timeRange.start == .zero)
        #expect(timeRange.end == .zero)
    }
}
