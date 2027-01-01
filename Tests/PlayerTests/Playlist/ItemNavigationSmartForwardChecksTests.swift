//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ItemNavigationSmartForwardChecksTests {
    @Test
    func canAdvanceForOnDemandWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.live.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(player.canAdvanceToNextItem())
    }

    @Test
    func cannotAdvanceForOnDemandWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .onDemand)
        #expect(!player.canAdvanceToNextItem())
    }

    @Test
    func canAdvanceForLiveWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.live.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .live)
        #expect(player.canAdvanceToNextItem())
    }

    @Test
    func cannotAdvanceForLiveWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.live.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .live)
        #expect(!player.canAdvanceToNextItem())
    }

    @Test
    func canAdvanceForDvrWithNextItem() async {
        let item1 = PlayerItem.simple(url: Stream.dvr.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        await expectEventually(player.streamType, equals: .dvr)
        #expect(player.canAdvanceToNextItem())
    }

    @Test
    func cannotAdvanceForDvrWithoutNextItem() async {
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectEventually(player.streamType, equals: .dvr)
        #expect(!player.canAdvanceToNextItem())
    }

    @Test
    func canAdvanceForUnknownWithNextItem() {
        let item1 = PlayerItem.simple(url: Stream.unavailable.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        #expect(player.streamType == .unknown)
        #expect(player.canAdvanceToNextItem())
    }

    @Test
    func cannotAdvanceForUnknownWithoutNextItem() {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        #expect(player.streamType == .unknown)
        #expect(!player.canAdvanceToNextItem())
    }
}
