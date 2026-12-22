//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import Nimble
import PillarboxCircumspect
import PillarboxStreams

@MainActor
final class AsyncSeekTests: TestCase {
    private func readyPlayer(url: URL = Stream.onDemand.url, streamType: StreamType = .onDemand) async -> Player {
        let player = Player(item: .simple(url: url))
        for await value in player.values(at: \.streamType) where value == streamType {
            break
        }
        return player
    }

    func testSeekWhenEmpty() async {
        let finished = await Player().seek(near(.zero))
        expect(finished).to(beTrue())
    }

    func testConsecutiveSeeks() async {
        let player = await readyPlayer()
        for seconds in [10, 20, 30] {
            let time = CMTime(value: CMTimeValue(seconds), timescale: 1)
            let finished = await player.seek(at(time))
            expect(finished).to(beTrue())
            expect(player.time()).to(equal(time, by: beClose(within: 0.5)))
        }
    }

    func testSeekToTime() async {
        let player = await readyPlayer()
        let time = CMTime(value: 10, timescale: 1)
        let finished = await player.seek(to: time)
        expect(finished).to(beTrue())
        // The optimal position might be a few seconds away from the requested time.
        expect(player.time()).to(equal(time, by: beClose(within: 5)))
    }

    func testSeekToChapter() async {
        let player = await readyPlayer()
        let time = CMTime(value: 10, timescale: 1)
        let chapter = Chapter(identifier: "chapter", title: "Chapter", timeRange: .init(start: time, duration: time))
        let finished = await player.seek(to: chapter)
        expect(finished).to(beTrue())
        expect(player.time()).to(equal(time, by: beClose(within: 0.5)))
    }

    func testSupersededSeek() async {
        let player = await readyPlayer()
        async let finished1 = player.seek(at(CMTime(value: 10, timescale: 1)), smooth: false)
        async let finished2 = player.seek(at(CMTime(value: 20, timescale: 1)), smooth: false)
        let results = await [finished1, finished2]
        expect(results).to(contain(true))
    }

    func testItemRemovalDuringSeek() async {
        let player = await readyPlayer()
        async let finished = player.seek(at(CMTime(value: 10, timescale: 1)))
        await Task.yield()
        player.removeAllItems()
        _ = await finished
    }

    func testSkips() async {
        let player = await readyPlayer()
        let finishedForward = await player.skipForward()
        expect(finishedForward).to(beTrue())
        expect(player.time()).to(beGreaterThan(.zero))
        let finishedBackward = await player.skip(.backward)
        expect(finishedBackward).to(beTrue())
    }

    func testSkipToDefault() async {
        let player = await readyPlayer(url: Stream.dvr.url, streamType: .dvr)
        await player.seek(at(player.seekableTimeRange.start))
        expect(player.canSkipToDefault()).to(beTrue())
        let finished = await player.skipToDefault()
        expect(finished).to(beTrue())
        expect(player.canSkipToDefault()).to(beFalse())
    }
}
