//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct SkipToDefaultChecksTests {
    @Test
    func cannotSkipWhenEmpty() {
        let player = Player()
        #expect(!player.canSkipToDefault())
    }

    @Test
    func cannotSkipForUnknown() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectEventually(player.streamType, equals: .unknown)
        #expect(!player.canSkipToDefault())
    }

    @Test
    func canSkipForOnDemand() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canSkipToDefault())
    }

    @Test
    func cannotSkipForDvrInLiveConditions() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.streamType, equals: .dvr)
        #expect(!player.canSkipToDefault())
    }

    @Test
    func canSkipForDvrInPastConditions() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.streamType, equals: .dvr)

        await waitUntil { done in
            player.seek(at(CMTime(value: 1, timescale: 1))) { _ in
                done()
            }
        }

        #expect(player.canSkipToDefault())
    }

    @Test
    func canSkipForLive() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        #expect(player.canSkipToDefault())
    }
}
