//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Testing

struct PositionTests {
    @Test
    func positionTo() {
        let position = to(CMTime(value: 1, timescale: 1), toleranceBefore: CMTime(value: 2, timescale: 1), toleranceAfter: CMTime(value: 3, timescale: 1))
        #expect(position.time == CMTime(value: 1, timescale: 1))
        #expect(position.toleranceBefore == CMTime(value: 2, timescale: 1))
        #expect(position.toleranceAfter == CMTime(value: 3, timescale: 1))
    }

    @Test
    func positionAt() {
        let position = at(CMTime(value: 1, timescale: 1))
        #expect(position.time == CMTime(value: 1, timescale: 1))
        #expect(position.toleranceBefore == .zero)
        #expect(position.toleranceAfter == .zero)
    }

    @Test
    func positionNear() {
        let position = near(CMTime(value: 1, timescale: 1))
        #expect(position.time == CMTime(value: 1, timescale: 1))
        #expect(position.toleranceBefore == .positiveInfinity)
        #expect(position.toleranceAfter == .positiveInfinity)
    }

    @Test
    func positionBefore() {
        let position = before(CMTime(value: 1, timescale: 1))
        #expect(position.time == CMTime(value: 1, timescale: 1))
        #expect(position.toleranceBefore == .positiveInfinity)
        #expect(position.toleranceAfter == .zero)
    }

    @Test
    func positionAfter() {
        let position = after(CMTime(value: 1, timescale: 1))
        #expect(position.time == CMTime(value: 1, timescale: 1))
        #expect(position.toleranceBefore == .zero)
        #expect(position.toleranceAfter == .positiveInfinity)
    }
}
