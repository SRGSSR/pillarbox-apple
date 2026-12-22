//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct SkipForwardTests {
    private func isSeekingPublisher(for player: Player) -> AnyPublisher<Bool, Never> {
        player.propertiesPublisher
            .slice(at: \.isSeeking)
            .eraseToAnyPublisher()
    }

    @Test
    func skipWhenEmpty() async {
        let player = Player()
        await waitUntil { done in
            player.skipForward { finished in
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
            player.skipForward { _ in
                expectClose(player.time().seconds, to: player.forwardSkipTime.seconds, within: player.chunkDuration.seconds)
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
            player.skipForward { finished in
                #expect(!finished)
            }

            player.skipForward { finished in
                expectClose(player.time().seconds, to: CMTimeMultiply(player.forwardSkipTime, multiplier: 2).seconds, within: player.chunkDuration.seconds)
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
            player.skipForward { finished in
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
            player.skipForward { finished in
                expectClose(player.time().seconds, to: headTime.seconds, within: player.chunkDuration.seconds)
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func skipNearEndDoesNotSeekAnymore() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.time() == .zero)
        let seekTo = Stream.onDemand.duration - CMTime(value: 1, timescale: 1)

        await waitUntil { done in
            player.seek(at(seekTo)) { finished in
                #expect(finished)
                done()
            }
        }

        await expectNothingPublished(from: isSeekingPublisher(for: player).dropFirst(), during: .seconds(2)) {
            player.skipForward()
        }
    }

    @Test
    func skipNearEndCompletion() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.time() == .zero)
        let seekTo = Stream.onDemand.duration - CMTime(value: 1, timescale: 1)

        await waitUntil { done in
            player.seek(at(seekTo)) { finished in
                #expect(finished)
                done()
            }
        }

        await waitUntil { done in
            player.skipForward { finished in
                #expect(finished)
                expectClose(player.time().seconds, to: seekTo.seconds, within: 0.5)
                done()
            }
        }
    }
}
