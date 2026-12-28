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
struct AsyncSeekTests {
    private func readyPlayer(url: URL, streamType: StreamType) async -> Player {
        let player = Player(item: .simple(url: url))
        for await value in player.values(at: \.streamType) where value == streamType {
            break
        }
        return player
    }

    @Test
    func seekWhenEmpty() async {
        let finished = await Player().seek(near(.zero))
        #expect(finished)
    }

    @Test
    func consecutiveSeeks() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        for seconds in [10, 20, 30] {
            let time = CMTime(value: CMTimeValue(seconds), timescale: 1)
            let finished = await player.seek(at(time))
            #expect(finished)
            expectClose(player.time().seconds, to: time.seconds, within: 0.5)
        }
    }

    @Test
    func seekToTime() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        let time = CMTime(value: 10, timescale: 1)
        let finished = await player.seek(to: time)
        #expect(finished)
        // The optimal position might be a few seconds away from the requested time.
        expectClose(player.time().seconds, to: time.seconds, within: 5)
    }

    @Test
    func seekToChapter() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        let time = CMTime(value: 10, timescale: 1)
        let chapter = Chapter(identifier: "chapter", title: "Chapter", timeRange: .init(start: time, duration: time))
        let finished = await player.seek(to: chapter)
        #expect(finished)
        expectClose(player.time().seconds, to: time.seconds, within: 0.5)
    }

    @Test
    func supersededSeek() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        async let finished1 = player.seek(at(CMTime(value: 10, timescale: 1)), smooth: false)
        async let finished2 = player.seek(at(CMTime(value: 20, timescale: 1)), smooth: false)
        let results = await [finished1, finished2]
        #expect(results.contains(true))
    }

    @Test
    func itemRemovalDuringSeek() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        async let finished = player.seek(at(CMTime(value: 10, timescale: 1)))
        await Task.yield()
        player.removeAllItems()
        _ = await finished
    }

    @Test
    func skips() async {
        let player = await readyPlayer(url: Stream.onDemand.url, streamType: .onDemand)
        let finishedForward = await player.skipForward()
        #expect(finishedForward)
        #expect(player.time() > .zero)
        let finishedBackward = await player.skip(.backward)
        #expect(finishedBackward)
    }

    @Test
    func skipToDefault() async {
        let player = await readyPlayer(url: Stream.dvr.url, streamType: .dvr)
        await player.seek(at(player.seekableTimeRange.start))
        #expect(player.canSkipToDefault())
        let finished = await player.skipToDefault()
        #expect(finished)
        #expect(!player.canSkipToDefault())
    }
}
