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
struct SkipBackwardTests {
    @Test
    func skipWhenEmpty() async {
        let player = Player()
        await waitUntil { done in
            player.skipBackward { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipForOnDemand() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.time() == .zero)

        await waitUntil { done in
            player.skipBackward { _ in
                #expect(player.time() == .zero)
                done()
            }
        }
    }

    @Test
    func multipleSkipsForOnDemand() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.time() == .zero)

        await waitUntil { done in
            player.skipBackward { finished in
                #expect(!finished)
            }

            player.skipBackward { finished in
                #expect(player.time() == .zero)
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipForLive() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        await waitUntil { done in
            player.skipBackward { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipForDvr() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.streamType, equals: .dvr)
        let headTime = player.time()
        await waitUntil { done in
            player.skipBackward { finished in
                expectClose(player.time().seconds, to: (headTime + player.backwardSkipTime).seconds, within: player.chunkDuration.seconds)
                #expect(finished)
                done()
            }
        }
    }
}
