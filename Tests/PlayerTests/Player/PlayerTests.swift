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

private struct MockError: Error {}

@MainActor
struct PlayerTests {
    @Test
    func deallocation() {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        var player: Player? = .init(item: item)

        weak let weakPlayer = player
        autoreleasepool {
            player = nil
        }
        #expect(weakPlayer == nil)
    }

    @Test
    func emptyPlayerChangeObservation() async {
        let player = Player()
        await expectSuccess(from: player.objectWillChange.first()) {
            player.togglePlayPause()
        }
    }

    @Test
    func timesWhenEmpty() async {
        let player = Player()
        await expectAlways(player.time() == .invalid, during: .seconds(1))
    }

    @Test
    func timesInEmptyRange() async {
        let player = Player(item: .simple(url: Stream.live.url))
        await expectEventually(player.seekableTimeRange != .invalid)
        player.play()
        await expectAlways(player.time() != .invalid, during: .seconds(1))
    }

    @Test
    func metadataUpdatesMustNotChangePlayerItem() async {
        let player = Player(item: .playable(
            url: Stream.onDemand.url,
            metadata: .init(title: "title1"),
            updatedWithMetadata: .init(title: "title2"),
            interval: 1
        ))
        await expectEventually(player.queuePlayer.currentItem?.url, equals: Stream.onDemand.url)
        let currentItem = player.queuePlayer.currentItem
        await expectAlways(player.queuePlayer.currentItem == currentItem, during: .seconds(2))
    }

    @Test
    func retrieveCurrentValueOnSubscription() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(!player.properties.isBuffering)
        await expectAtLeastEqualPublished(
            values: [false],
            from: player.propertiesPublisher.slice(at: \.isBuffering)
        )
    }

    @Test
    func preloadedItems() async {
        let player = Player(items: [
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.onDemand.url),
        ])
        let expectedResources: [Resource] = [
            .simple(url: Stream.onDemand.url),
            .simple(url: Stream.onDemand.url),
            .loading(),
        ]
        await expectEventually(beSimilar()(player.items.map(\.content.resource), expectedResources))
        await expectAlways(beSimilar()(player.items.map(\.content.resource), expectedResources), during: .seconds(1))
    }

    @Test
    func noMetricsWhenFailed() async {
        let player = Player(item: .failing(with: MockError(), after: 0.1))
        await expectAlways(player.metrics() == nil, during: .seconds(1))
    }
}
