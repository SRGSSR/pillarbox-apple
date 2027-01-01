//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ItemMoveBeforeTests {
    @Test
    func movePreviousItemBeforeNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item1, before: item3))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func movePreviousItemBeforeCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.move(item1, before: item3))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func movePreviousItemBeforePreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.advanceToNextItem()
        #expect(player.move(item2, before: item1))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func moveCurrentItemBeforeNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.move(item1, before: item3))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func moveCurrentItemBeforePreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item2, before: item1))
        #expect(player.items == [item2, item1, item3])
    }

    @Test
    func moveNextItemBeforePreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item3, before: item1))
        #expect(player.items == [item3, item1, item2])
    }

    @Test
    func moveNextItemBeforeCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        #expect(player.move(item3, before: item2))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveNextItemBeforeNextItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        #expect(player.move(item3, before: item2))
        #expect(player.items == [item1, item3, item2])
    }

    @Test
    func moveItemBeforeIdenticalItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, before: item))
        #expect(player.items == [item])
    }

    @Test
    func moveItemBeforeItemAlreadyAtExpectedLocation() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(!player.move(item1, before: item2))
        #expect(player.items == [item1, item2])
    }

    @Test
    func moveForeignItemBeforeItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(foreignItem, before: item))
        #expect(player.items == [item])
    }

    @Test
    func moveBeforeForeignItem() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let foreignItem = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, before: foreignItem))
        #expect(player.items == [item])
    }

    @Test
    func moveItemBeforeFirstItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.move(item2, before: item1))
        #expect(player.items == [item2, item1])
    }

    @Test
    func moveBeforeNil() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.move(item2, before: nil))
        #expect(player.items == [item2, item1])
    }

    @Test
    func moveFirstItemBeforeNil() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item])
        #expect(!player.move(item, before: nil))
        #expect(player.items == [item])
    }
}
