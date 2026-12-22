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
struct ItemNavigationBackwardChecksTests {
    private static func configuration() -> PlayerConfiguration {
        .init(navigationMode: .immediate)
    }

    @Test
    func canReturnToPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnToPreviousItemAtFront() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnToPreviousItemWhenEmpty() {
        let player = Player()
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func wrapAtFrontWithRepeatAll() {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.repeatMode = .all
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForOnDemandAtBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandNearBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .onDemand)

        await waitUntil { done in
            player.seek(at(CMTime(value: 1, timescale: 1))) { _ in
                done()
            }
        }

        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandAtBeginningWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandNotAtBeginning() async {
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

        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForLiveWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.live.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .live)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForLiveWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.live.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .live)
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForDvrWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .dvr)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForDvrWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item, configuration: Self.configuration())
        await expectEventually(player.streamType, equals: .dvr)
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForUnknownWithPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2], configuration: Self.configuration())
        player.advanceToNextItem()
        #expect(player.streamType == .unknown)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForUnknownWithoutPreviousItem() {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item, configuration: Self.configuration())
        #expect(player.streamType == .unknown)
        #expect(!player.canReturnToPreviousItem())
    }
}
