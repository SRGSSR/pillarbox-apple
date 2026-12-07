//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Nimble

final class TimeRangeTests: TestCase {
    func testInvalidTimeRange() {
        let timeRange = TimeRange(kind: .blocked, start: .init(value: 10, timescale: 1), end: .init(value: 5, timescale: 1))
        expect(timeRange.start).to(equal(.zero))
        expect(timeRange.end).to(equal(.zero))
    }
}
