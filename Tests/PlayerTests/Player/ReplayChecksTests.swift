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
struct ReplayChecksTests {
    @Test
    func emptyPlayer() {
        let player = Player()
        #expect(!player.canReplay())
    }

    @Test
    func withOneGoodItem() {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        #expect(!player.canReplay())
    }

    @Test
    func withOneGoodItemPlayedEntirely() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.play()
        await expectEventually(player.canReplay())
    }

    @Test
    func unavailableUntilEndedItemIsRemoved() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        var canReplayWhenEnded = true
        let cancellable = player.propertiesPublisher
            .slice(at: \.playbackState)
            .filter { $0 == .ended }
            .sink { _ in canReplayWhenEnded = player.canReplay() }
        player.play()
        await expectEventually(player.canReplay())
        #expect(!canReplayWhenEnded)
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func withOneBadItemConsumed() async {
        // This item is consumed by the player when failing.
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectEventually(player.canReplay())
    }

    @Test
    func withOneBadItemNotConsumed() async {
        // This item is not consumed by the player when failing (for an unknown reason).
        let player = Player(item: .simple(url: Stream.unauthorized.url))
        await expectEventually(player.canReplay())
    }

    @Test
    func withManyGoodItems() async {
        let player = Player(items: [
            .simple(url: Stream.shortOnDemand.url),
            .simple(url: Stream.shortOnDemand.url),
        ])
        player.play()
        await expectEventually(player.canReplay())
    }

    @Test
    func withManyBadItems() async {
        let player = Player(items: [
            .simple(url: Stream.unavailable.url),
            .simple(url: Stream.unavailable.url),
        ])
        player.play()
        await expectEventually(player.canReplay())
    }

    @Test
    func withOneGoodItemAndOneBadItem() async {
        let player = Player(items: [
            .simple(url: Stream.shortOnDemand.url),
            .simple(url: Stream.unavailable.url),
        ])
        player.play()
        await expectEventually(player.canReplay())
    }

    @Test
    func withOneLongGoodItemAndOneBadItem() async {
        let player = Player(items: [
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.unavailable.url),
        ])
        player.play()
        await expectAlways(!player.canReplay(), during: .milliseconds(500))
    }

    @Test
    func withPauseActionAtItemEnd() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.actionAtItemEnd = .pause
        player.play()
        await expectEventually(player.canReplay())
    }

    @Test
    func withAdvanceToPauseActionAtItemEndChange() async {
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        player.play()
        await expectEventually(player.canReplay())

        player.actionAtItemEnd = .pause
        #expect(player.canReplay())
    }
}
