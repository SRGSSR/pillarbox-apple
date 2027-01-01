//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct SkipForwardChecksTests {
    @Test
    func cannotSkipWhenEmpty() {
        let player = Player()
        #expect(!player.canSkipForward())
    }

    @Test
    func canSkipForOnDemand() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canSkipForward())
    }

    @Test
    func cannotSkipForLive() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        #expect(!player.canSkipForward())
    }

    @Test
    func cannotSkipForDvr() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.streamType, equals: .dvr)
        #expect(!player.canSkipForward())
    }
}
