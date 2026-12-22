//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ItemInsertionAfterTests {
    @Test
    func insertItemAfterNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, after: item2))
        #expect(player.items == [item1, item2, insertedItem, item3])
    }

    @Test
    func insertItemAfterCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, after: item2))
        #expect(player.items == [item1, item2, insertedItem, item3])
    }

    @Test
    func insertItemAfterPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, after: item2))
        #expect(player.items == [item1, item2, insertedItem, item3])
    }

    @Test
    func insertItemAfterLastItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, after: item2))
        #expect(player.items == [item1, item2, insertedItem])
    }

    @Test
    func insertItemAfterIdenticalItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(!player.insert(item1, after: item2))
        #expect(player.items == [item1, item2])
    }

    @Test
    func insertItemAfterForeignItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.insert(insertedItem, after: foreignItem))
        #expect(player.items == [item])
    }

    @Test
    func insertItemAfterNil() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.insert(insertedItem, after: nil))
        #expect(player.items == [item, insertedItem])
    }

    @Test
    func appendItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        let insertedItem = PlayerItem.simple(url: Stream.onDemand.url)
        #expect(player.append(insertedItem))
        #expect(player.items == [item, insertedItem])
    }
}
