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
struct ItemNavigationForwardTests {
    @Test
    func advanceToNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceToNextItemAtBack() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceToNextItemOnFailedItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.currentItem == item3)
    }

    @Test
    func playerPreloadedItemCount() {
        let player = Player(items: [
            PlayerItem.simple(url: Stream.onDemand.url),
            PlayerItem.simple(url: Stream.squareOnDemand.url),
            PlayerItem.simple(url: Stream.mediumOnDemand.url),
            PlayerItem.simple(url: Stream.onDemand.url),
            PlayerItem.simple(url: Stream.shortOnDemand.url),
        ])
        player.advanceToNextItem()

        let items = player.queuePlayer.items()
        #expect(items.count == player.configuration.preloadedItems)
    }

    @Test
    func wrapAtBackWithRepeatAll() {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.repeatMode = .all
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func advanceForOnDemandWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.live.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .onDemand)
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceForOnDemandWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .onDemand)
        player.advanceToNextItem()
        #expect(player.currentItem == item)
    }

    @Test
    func advanceForLiveWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.live.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .live)
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceForLiveWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.live.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .live)
        player.advanceToNextItem()
        #expect(player.currentItem == item)
    }

    @Test
    func advanceForDvrWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.dvr.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .dvr)
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceForDvrWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .dvr)
        player.advanceToNextItem()
        #expect(player.currentItem == item)
    }

    @Test
    func advanceForUnknownWithNextItem() {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.streamType == .unknown)
        player.advanceToNextItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func advanceForUnknownWithoutNextItem() {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        #expect(player.streamType == .unknown)
        player.advanceToNextItem()
        #expect(player.currentItem == item)
    }
}
