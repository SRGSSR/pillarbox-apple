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
struct SeekChecksTests {
    @Test
    func cannotSeekWithEmptyPlayer() {
        let player = Player()
        #expect(!player.canSeek(to: .zero))
    }

    @Test
    func canSeekInTimeRange() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canSeek(to: CMTimeMultiplyByFloat64(Stream.onDemand.duration, multiplier: 0.5)))
    }

    @Test
    func cannotSeekInEmptyTimeRange() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.streamType, equals: .live)
        #expect(!player.canSeek(to: .zero))
    }

    @Test
    func canSeekToTimeRangeStart() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canSeek(to: player.seekableTimeRange.start))
    }

    @Test
    func canSeekToTimeRangeEnd() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canSeek(to: player.seekableTimeRange.end))
    }

    @Test
    func cannotSeekBeforeTimeRangeStart() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canSeek(to: CMTime(value: -10, timescale: 1)))
    }

    @Test
    func cannotSeekAfterTimeRangeEnd() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canSeek(to: player.seekableTimeRange.end + CMTime(value: 1, timescale: 1)))
    }

    @Test
    func cannotSeekToInvalidTime() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canSeek(to: .invalid))
    }

    @Test
    func cannotSeekToIndefiniteTime() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canSeek(to: .indefinite))
    }
}
