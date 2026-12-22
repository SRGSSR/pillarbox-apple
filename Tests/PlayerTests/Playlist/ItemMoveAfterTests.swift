//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ItemMoveAfterTests {
    @Test
    func movePreviousItemAfterNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item1, after: item3))
        #expect(player.items == [item2, item3, item1])
    }

    @Test
    func movePreviousItemAfterCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.move(item1, after: item3))
        #expect(player.items == [item2, item3, item1])
    }

    @Test
    func movePreviousItemAfterPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.move(item1, after: item2))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func moveCurrentItemAfterNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.move(item1, after: item2))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func moveCurrentItemAfterPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.move(item3, after: item1))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveNextItemAfterPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item3, after: item1))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveNextItemAfterCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.move(item3, after: item1))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveNextItemAfterNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.move(item2, after: item3))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveItemAfterIdenticalItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, after: item))
        #expect(player.items == [item])
    }

    @Test
    func moveItemAfterItemAlreadyAtExpectedLocation() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(!player.move(item2, after: item1))
        #expect(player.items == [item1, item2])
    }

    @Test
    func moveForeignItemAfterItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(foreignItem, after: item))
        #expect(player.items == [item])
    }

    @Test
    func moveItemAfterForeignItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, after: foreignItem))
        #expect(player.items == [item])
    }

    @Test
    func moveItemAfterLastItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.move(item1, after: item2))
        #expect(player.items == [item2, item1])
    }

    @Test
    func moveItemAfterNil() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.move(item1, after: nil))
        #expect(player.items == [item2, item1])
    }

    @Test
    func moveLastItemAfterNil() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, after: nil))
        #expect(player.items == [item])
    }
}
