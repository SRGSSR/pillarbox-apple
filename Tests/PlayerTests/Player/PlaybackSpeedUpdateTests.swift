//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct PlaybackSpeedUpdateTests {
    @Test
    func updateIndefiniteWithValue() {
        let speed = PlaybackSpeed.indefinite
        let updatedSpeed = speed.updated(with: .value(2))
        #expect(updatedSpeed.value == 2)
        #expect(updatedSpeed.range == nil)
    }

    @Test
    func updateIndefiniteWithRange() {
        let speed = PlaybackSpeed.indefinite
        let updatedSpeed = speed.updated(with: .range(0...2))
        #expect(updatedSpeed.value == 1)
        #expect(updatedSpeed.range == 0...2)
    }

    @Test
    func updateDefiniteWithSameRange() {
        let speed = PlaybackSpeed(value: 2, range: 0...2)
        let updatedSpeed = speed.updated(with: .range(0...2))
        #expect(updatedSpeed.value == 2)
        #expect(updatedSpeed.range == 0...2)
    }

    @Test
    func updateDefiniteWithIndefiniteRange() {
        let speed = PlaybackSpeed(value: 2, range: 0...2)
        let updatedSpeed = speed.updated(with: .range(nil))
        #expect(updatedSpeed.value == 1)
        #expect(updatedSpeed.range == nil)
    }
}
