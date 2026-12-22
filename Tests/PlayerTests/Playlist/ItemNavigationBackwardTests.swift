//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ItemNavigationBackwardTests {
    private static func configuration() -> PlayerConfiguration {
        .init(navigationMode: .immediate)
    }

    @Test
    func returnToPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnToPreviousItemAtFront() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnToPreviousItemOnFailedItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.advanceToNextItem()
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func wrapAtFrontWithRepeatAll() {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.repeatMode = .all
        player.returnToPreviousItem()
        #expect(player.currentItem == item2)
    }

    @Test
    func returnForOnDemandAtBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .onDemand)
        player.returnToPreviousItem()
        #expect(player.currentItem == item)
    }

    @Test
    func returnForOnDemandNearBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .onDemand)

        await waitUntil { done in
            player.seek(at(CMTime(value: 1, timescale: 1))) { _ in
                done()
            }
        }

        player.returnToPreviousItem()
        #expect(player.currentItem == item)
        await expectAlways(player.time() != .zero, during: .seconds(3))
    }

    @Test
    func returnForOnDemandAtBeginningWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .onDemand)
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnForOnDemandNotAtBeginning() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .onDemand)

        await waitUntil { done in
            player.seek(at(CMTime(value: 5, timescale: 1))) { _ in
                done()
            }
        }
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
        await expectEventually(player.time(), equals: .zero)
    }

    @Test
    func returnForLiveWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.live.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .live)
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnForLiveWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.live.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .live)
        player.returnToPreviousItem()
        #expect(player.currentItem == item)
    }

    @Test
    func returnForDvrWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .dvr)
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnForDvrWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .dvr)
        player.returnToPreviousItem()
        #expect(player.currentItem == item)
    }

    @Test
    func returnForUnknownWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .unknown)
        player.returnToPreviousItem()
        #expect(player.currentItem == item1)
    }

    @Test
    func returnForUnknownWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .unknown)
        player.returnToPreviousItem()
        #expect(player.currentItem == item)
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
        player.returnToPreviousItem()

        let items = player.queuePlayer.items()
        #expect(items.count == player.configuration.preloadedItems)
    }
}
