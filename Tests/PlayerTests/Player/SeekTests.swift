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
struct SeekTests {
    @Test
    func seekWhenEmpty() async {
        let player = Player()
        await waitUntil { done in
            player.seek(near(.zero)) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func seekInTimeRange() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.seek(near(CMTimeMultiplyByFloat64(Stream.onDemand.duration, multiplier: 0.5))) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func seekInEmptyTimeRange() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        await waitUntil { done in
            player.seek(near(.zero)) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func seekToTimeRangeStart() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.seek(near(player.seekableTimeRange.start)) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func seekToTimeRangeEnd() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.seek(near(player.seekableTimeRange.end)) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func seekBeforeTimeRangeStart() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.seek(near(CMTime(value: -10, timescale: 1))) { finished in
                #expect(finished)
                #expect(player.time() == .zero)
                done()
            }
        }
    }

    @Test
    func seekAfterTimeRangeEnd() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        await waitUntil { done in
            player.seek(near(player.seekableTimeRange.end + CMTime(value: 10, timescale: 1))) { finished in
                #expect(finished)
                expectClose(player.time().seconds, to: player.seekableTimeRange.end.seconds, within: 1)
                done()
            }
        }
    }

    @Test
    func timesDuringSeekBeforeTimeRangeStart() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        player.play()
        player.seek(near(CMTime(value: -10, timescale: 1))) { _ in }
        await expectAlways(player.time() >= player.seekableTimeRange.start, during: .seconds(1))
    }

    @Test
    func onDemandStartAtTime() async {
        let player = Player(item: .custom(
            assetProviderType: PositionAssetLoaderProvider.self,
            url: Stream.onDemand.url,
            metadata: .init(customData: at(.init(value: 10, timescale: 1)))
        ))
        await expectEventually(player.time().seconds, equals: 10)
    }

    @Test
    func dvrStartAtTime() async {
        let player = Player(item: .custom(
            assetProviderType: PositionAssetLoaderProvider.self,
            url: Stream.dvr.url,
            metadata: .init(customData: at(.init(value: 10, timescale: 1)))
        ))
        await expectEventually(player.time().seconds, equals: 10)
    }

    @Test
    func seekToDateWithStreamSupport() async {
        let player = Player(item: .simple(url: Stream.dvrWithDate.url))
        await expectEventually(player.date() != nil)
        await waitUntil { done in
            player.seek(to: player.dvrMiddleDate()) { finished in
                #expect(finished)
                done()
            }
        }
    }

    @Test
    func failingSeekToDateWithoutStreamSupport() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.streamType, equals: .dvr)
        await waitUntil { done in
            player.seek(to: player.dvrMiddleDate()) { finished in
                #expect(!finished)
                done()
            }
        }
    }
}

private extension Player {
    func dvrMiddleDate() -> Date {
        (date() ?? .now).addingTimeInterval(-seekableTimeRange.duration.seconds / 2)
    }
}
