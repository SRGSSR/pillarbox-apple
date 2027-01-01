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
struct ReplayTests {
    @Test
    func withOneGoodItem() {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.replay()
        #expect(player.currentItem == item)
    }

    @Test
    func withOneGoodItemPlayedEntirely() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.play()
        await expectEventually(player.currentItem == nil)
        player.replay()
        await expectEventually(player.currentItem, equals: item)
    }

    @Test
    func withOneBadItem() async {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        await expectAlways(player.currentItem == item, during: .milliseconds(500))
        player.replay()
        await expectAlways(player.currentItem == item, during: .milliseconds(500))
    }

    @Test
    func withManyGoodItems() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        player.play()
        await expectEventually(player.currentItem, equals: item2)
        player.replay()
        #expect(player.currentItem == item2)
    }

    @Test
    func withManyBadItems() async {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2])
        player.play()
        await expectAlways(player.currentItem == item1, during: .milliseconds(500))
        player.replay()
        await expectAlways(player.currentItem == item1, during: .milliseconds(500))
    }

    @Test
    func withOneGoodItemAndOneBadItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2])
        player.play()
        await expectEventually(player.currentItem, equals: item2)
        player.replay()
        #expect(player.currentItem == item2)
    }

    @Test
    func resumePlaybackIfNeeded() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.play()
        await expectEventually(player.currentItem == nil)
        player.pause()
        player.replay()
        await expectEventually(player.currentItem, equals: item)
        await expectEventually(player.playbackState, equals: .playing)
    }

    @Test
    func withPauseActionAtItemEnd() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.actionAtItemEnd = .pause
        player.play()
        await expectEventually(player.canReplay())
        let playerItem = player.queuePlayer.currentItem

        player.replay()
        #expect(player.currentItem == item)
        #expect(player.queuePlayer.currentItem == playerItem)
        await expectEventually(player.playbackState, equals: .playing)
        expectClose(player.time().seconds, to: 0, within: 0.5)
    }

    @Test
    func withAdvanceToPauseActionAtItemEndChange() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.play()
        await expectEventually(player.canReplay())

        player.actionAtItemEnd = .pause
        player.replay()
        #expect(player.currentItem == item)
        await expectEventually(player.playbackState, equals: .playing)
        expectClose(player.time().seconds, to: 0, within: 0.5)
    }

    @Test
    func ignoredWhilePlaying() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        player.resume(at(.init(value: 20, timescale: 1)), in: item)
        await expectEventually(player.playbackState, equals: .paused)
        #expect(player.time().seconds == 20)

        player.replay()
        await expectAlways(abs(player.time().seconds - 20) <= 0.5, during: .seconds(1))
    }
}
