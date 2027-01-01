//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ItemInsertionBeforeTests {
    @Test
    func insertItemBeforeNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, before: item2))
        #expect(player.items == [item1, insertedItem, item2, item3])
    }

    @Test
    func insertItemBeforeCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, before: item2))
        #expect(player.items == [item1, insertedItem, item2, item3])
    }

    @Test
    func insertItemBeforePreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, before: item2))
        #expect(player.items == [item1, insertedItem, item2, item3])
    }

    @Test
    func insertItemBeforeFirstItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, before: item1))
        #expect(player.items == [insertedItem, item1, item2])
    }

    @Test
    func insertItemBeforeIdenticalItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(!player.insert(item1, before: item2))
        #expect(player.items == [item1, item2])
    }

    @Test
    func insertItemBeforeForeignItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.insert(insertedItem, before: foreignItem))
        #expect(player.items == [item])
    }

    @Test
    func insertItemBeforeNil() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, before: nil))
        #expect(player.items == [insertedItem, item])
    }

    @Test
    func prependItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.prepend(insertedItem))
        #expect(player.items == [insertedItem, item])
    }
}
