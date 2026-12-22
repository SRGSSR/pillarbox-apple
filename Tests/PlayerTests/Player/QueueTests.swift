//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct QueueTests {
    @Test
    func whenEmpty() {
        let player = Player()
        #expect(player.urls.isEmpty)
        #expect(player.currentItem == nil)
    }

    @Test
    func playableItem() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        await expectEventually(player.urls, equals: [
            Stream.shortOnDemand.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func entirePlayback() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.play()
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == nil)
    }

    @Test
    func failingUnavailableItem() async {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item)
    }

    @Test
    func failingUnauthorizedItem() async {
        let item = PlayerItem.simple(url: Stream.unauthorized.url)
        let player = Player(item: item)
        await expectEventually(player.urls, equals: [
            Stream.unauthorized.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func failingMp3Item() async {
        let item = PlayerItem.simple(url: Stream.unavailableMp3.url)
        let player = Player(item: item)
        // The item is quickly removed when failing.
        await expectAtLeastEqualPublished(
            values: [Stream.unavailableMp3.url],
            from: player.queuePlayer.publisher(for: \.currentItem)
                .compactMap(\.?.url)
                .filter { $0 == Stream.unavailableMp3.url }
        )
        #expect(player.currentItem == item)
    }

    @Test
    func betweenPlayableItems() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.play()

        await expectEventually(player.urls, equals: [
            Stream.shortOnDemand.url,
            Stream.onDemand.url,
        ])
        #expect(player.currentItem == item1)

        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item2)
    }

    @Test
    func failingUnavailableItemFollowedByPlayableItem() async {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item1)
    }

    @Test
    func failingUnauthorizedItemFollowedByPlayableItem() async {
        let item1 = PlayerItem.simple(url: Stream.unauthorized.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item1)
    }

    @Test
    func failingMp3ItemFollowedByPlayableItem() async {
        let item1 = PlayerItem.simple(url: Stream.unavailableMp3.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item1)
    }

    @Test
    func failingItemUnavailableBetweenPlayableItems() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.play()
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item2)
    }

    @Test
    func failingMp3ItemBetweenPlayableItems() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailableMp3.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.play()
        await expectEventually(player.urls.isEmpty)
        #expect(player.currentItem == item2)
    }

    @Test
    func playableItemReplacingFailingUnavailableItem() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        player.items = [item]
        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func playableItemReplacingFailingUnauthorizedItem() async {
        let player = Player(item: .simple(url: Stream.unauthorized.url))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        player.items = [item]
        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func playableItemReplacingFailingMp3Item() async {
        let player = Player(item: .simple(url: Stream.unavailableMp3.url))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        player.items = [item]
        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func replaceCurrentItem() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        player.items = [item]
        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item)
    }

    @Test
    func removeCurrentItemFollowedByPlayableItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.remove(item1)
        await expectEventually(player.urls, equals: [
            Stream.onDemand.url
        ])
        #expect(player.currentItem == item2)
    }

    @Test
    func removeAllItems() {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.removeAllItems()
        #expect(player.urls.isEmpty)
    }
}
