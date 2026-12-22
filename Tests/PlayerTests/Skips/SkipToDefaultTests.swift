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
struct SkipToDefaultTests {
    @Test
    func skipWhenEmpty() async {
        let player = Player()
        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                #expect(player.time() == .invalid)
                done()
            }
        }
    }

    @Test
    func skipForUnknown() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectEventually(player.streamType, equals: .unknown)
        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                #expect(player.time() == .zero)
                done()
            }
        }
    }

    @Test
    func skipForOnDemand() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                #expect(player.time() == .zero)
                done()
            }
        }
    }

    @Test
    func skipForLive() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipForDvrInLiveConditions() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .dvr)
        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipForDvrInPastConditions() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .dvr)

        await waitUntil { done in
            player.seek(at(CMTime(value: 1, timescale: 1))) { finished in
                #expect(finished)
                done()
            }
        }

        await waitUntil { done in
            player.skipToDefault { finished in
                #expect(finished)
                done()
            }
        }
    }
}
