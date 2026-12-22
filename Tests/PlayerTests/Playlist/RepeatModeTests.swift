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
struct RepeatModeTests {
    @Test
    func repeatOne() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.repeatMode = .one
        player.play()
        await expectAlways(player.currentItem == item1, during: .seconds(2))
        player.repeatMode = .off
        await expectEventually(player.currentItem, equals: item2)
    }

    @Test
    func repeatAll() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(items: [item1, item2])
        player.repeatMode = .all
        player.play()
        await expectEventually(player.currentItem, equals: item1)
        await expectEventually(player.currentItem, equals: item2)
        await expectEventually(player.currentItem, equals: item1)
        player.repeatMode = .off
        await expectEventually(player.currentItem, equals: item2)
        await expectEventually(player.currentItem == nil)
    }

    @Test
    func repeatModeUpdateDoesNotRestartPlayback() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.play()
        await expectEventually(player.streamType, equals: .onDemand)
        player.repeatMode = .one
        await expectAlways(player.streamType != .unknown, during: .milliseconds(100))
    }

    @Test
    func repeatModeUpdateDoesNotReplay() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.play()
        await expectEventually(player.currentItem == nil)
        player.repeatMode = .one
        await expectAlways(player.currentItem == nil, during: .milliseconds(100))
    }
}
