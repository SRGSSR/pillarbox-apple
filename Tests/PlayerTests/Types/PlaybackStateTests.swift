//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Testing

struct PlaybackStateTests {
    @Test
    func allCases() {
        #expect(PlaybackState(itemStatus: .unknown, rate: 0) == .idle)
        #expect(PlaybackState(itemStatus: .unknown, rate: 1) == .idle)
        #expect(PlaybackState(itemStatus: .readyToPlay, rate: 0) == .paused)
        #expect(PlaybackState(itemStatus: .readyToPlay, rate: 1) == .playing)
        #expect(PlaybackState(itemStatus: .ended, rate: 0) == .ended)
        #expect(PlaybackState(itemStatus: .ended, rate: 1) == .ended)
    }
}
