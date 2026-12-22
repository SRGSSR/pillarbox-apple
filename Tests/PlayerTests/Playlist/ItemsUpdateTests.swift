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
struct ItemsUpdateTests {
    @Test
    func updateWithCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let item4 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.items = [item4, item3, item1]
        #expect(player.items == [item4, item3, item1])
        #expect(player.currentItem == item1)
    }

    @Test
    func updateWithCurrentItemMustNotInterruptPlayback() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemandWithForcedAndUnforcedLegibleOptions.url)
        let item3 = PlayerItem.simple(url: Stream.onDemandWithSingleAudibleOption.url)
        let item4 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2, item3])
        await expectEventually(player.queuePlayer.currentItem?.url, equals: Stream.onDemand.url)
        player.items = [item4, item3, item1]
        await expectAlways(player.queuePlayer.currentItem?.url == Stream.onDemand.url, during: .seconds(2))
    }

    @Test
    func updateWithoutCurrentItem() {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let item3 = PlayerItem.simple(url: Stream.onDemand.url)
        let item4 = PlayerItem.simple(url: Stream.onDemand.url)
        let item5 = PlayerItem.simple(url: Stream.onDemand.url)
        let item6 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2, item3])
        player.items = [item4, item5, item6]
        #expect(player.items == [item4, item5, item6])
        #expect(player.currentItem == item4)
    }
}
