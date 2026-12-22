//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct PlaybackSpeedTests {
    @Test
    func noValueClampingToIndefiniteRange() {
        let speed = PlaybackSpeed(value: 2, range: nil)
        #expect(speed.value == 2)
        #expect(speed.range == nil)
    }

    @Test
    func valueClampingToDefiniteRange() {
        let speed = PlaybackSpeed(value: 2, range: 1...1)
        #expect(speed.value == 1)
        #expect(speed.range == 1...1)
    }

    @Test
    func effectivePropertiesWhenIndefinite() {
        let speed = PlaybackSpeed.indefinite
        #expect(speed.effectiveValue == 1)
        #expect(speed.effectiveRange == 1...1)
    }

    @Test
    func effectivePropertiesWhenDefinite() {
        let speed = PlaybackSpeed(value: 2, range: 0...2)
        #expect(speed.effectiveValue == 2)
        #expect(speed.effectiveRange == 0...2)
    }
}
