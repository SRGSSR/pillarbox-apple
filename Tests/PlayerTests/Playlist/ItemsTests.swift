//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ItemsTests {
    @Test
    func itemsOnFirstItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.items == [item1, item2, item3])
        #expect(player.previousItems.isEmpty)
        #expect(player.nextItems == [item2, item3])
    }

    @Test
    func itemsOnMiddleItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.items == [item1, item2, item3])
        #expect(player.previousItems == [item1])
        #expect(player.nextItems == [item3])
    }

    @Test
    func itemsOnLastItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.items == [item1, item2, item3])
        #expect(player.previousItems == [item1, item2])
        #expect(player.nextItems.isEmpty)
    }

    @Test
    func empty() {
        let player = Player()
        #expect(player.currentItem == nil)
        #expect(player.items.isEmpty)
        #expect(player.nextItems.isEmpty)
        #expect(player.previousItems.isEmpty)
    }

    @Test
    func removeAll() {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        #expect(player.currentItem == item)
        player.removeAllItems()
        #expect(player.currentItem == nil)
    }

    @Test
    func appendAfterRemoveAll() {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.removeAllItems()
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        player.append(item)
        #expect(player.currentItem == item)
    }
}
