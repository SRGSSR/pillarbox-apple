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
struct ItemNavigationSmartBackwardChecksTests {
    @Test
    func canReturnForOnDemandAtBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandNearBeginningWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .onDemand)

        await waitUntil { done in
            player.seek(at(CMTime(value: 1, timescale: 1))) { _ in
                done()
            }
        }

        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandAtBeginningWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForOnDemandNotAtBeginning() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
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
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .live)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForLiveWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.live.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .live)
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForDvrWithPreviousItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        await expectEventually(player.streamType, equals: .dvr)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForDvrWithoutPreviousItem() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .dvr)
        #expect(!player.canReturnToPreviousItem())
    }

    @Test
    func canReturnForUnknownWithPreviousItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(items: [item1, item2])
        player.advanceToNextItem()
        #expect(player.streamType == .unknown)
        #expect(player.canReturnToPreviousItem())
    }

    @Test
    func cannotReturnForUnknownWithoutPreviousItem() {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        #expect(player.streamType == .unknown)
        #expect(!player.canReturnToPreviousItem())
    }
}
