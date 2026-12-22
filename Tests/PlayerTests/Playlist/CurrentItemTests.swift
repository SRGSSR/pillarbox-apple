//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct CurrentItemTests {
    @Test
    func currentItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        await expectAtLeastEqualPublished(
            values: [item1, item2, nil],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func currentItemWithFirstFailedItem() async {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        await expectAtLeastEqualPublished(
            values: [item1],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func currentItemWithMiddleFailedItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let item3 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2, item3])
        await expectAtLeastEqualPublished(
            values: [item1, item2],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func currentItemWithLastFailedItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2])
        await expectAtLeastEqualPublished(
            values: [item1, item2],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func currentItemWithFirstItemRemoved() async {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.error != nil)
        player.remove(item1)
        await expectAlways(player.currentItem == item2, during: .seconds(1))
    }

    @Test
    func currentItemWithSecondItemRemoved() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        await expectEventually(player.currentItem, equals: item2)
        await expectEventually(player.error != nil)
        player.remove(item2)
        await expectAlways(player.currentItem == item3, during: .seconds(1))
    }

    @Test
    func currentItemWithFailedItem() async {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [item],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        )
    }

    @Test
    func currentItemWithEmptyPlayer() {
        let player = Player()
        #expect(player.currentItem == nil)
    }

    @Test
    func slowFirstCurrentItem() async {
        let item1 = PlayerItem.playable(url: Stream.shortOnDemand.url, after: 1)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectAtLeastEqualPublished(
            values: [item1, item2],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func currentItemAfterPlayerEnded() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item])
        await expectAtLeastEqualPublished(
            values: [item, nil],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.play()
        }
    }

    @Test
    func setCurrentItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        await expectAtLeastEqualPublished(
            values: [item1, item2],
            from: player.changePublisher(at: \.currentItem).removeDuplicates()
        ) {
            player.currentItem = item2
        }
    }

    @Test
    func setCurrentItemUpdatePlayerCurrentItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        player.currentItem = item2
        await expectEventually(player.queuePlayer.currentItem?.url, equals: Stream.shortOnDemand.url)
    }

    @Test
    func playerPreloadedItemCount() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let item4 = PlayerItem.simple(url: Stream.onDemand.url)
        let item5 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3, item4, item5])
        player.currentItem = item3

        let items = player.queuePlayer.items()
        #expect(items.count == player.configuration.preloadedItems)
    }

    @Test
    func setCurrentItemWithUnknownItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item3 = PlayerItem.simple(url: Stream.mediumOnDemand.url)
        let player = Player(items: [item1, item2])
        player.currentItem = item3
        #expect(player.currentItem == item3)
        #expect(player.items == [item3, item2])
    }

    @Test
    func setCurrentItemToNil() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        #expect(player.currentItem == item)
        player.currentItem = nil
        #expect(player.currentItem == nil)
        #expect(player.items == [item])
        #expect(player.queuePlayer.items().isEmpty)
    }

    @Test
    func setCurrentItemToSameItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        player.play()
        await expectEventually(player.time().seconds > 1)
        player.pause()
        player.currentItem = item
        await expectAlways(player.playbackState == .paused, during: .seconds(1))
        #expect(player.currentItem == item)
        #expect(player.items == [item])
        #expect(player.time().seconds == 0)
    }
}
