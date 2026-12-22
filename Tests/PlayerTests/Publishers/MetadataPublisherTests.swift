//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct MetadataPublisherTests {
    private static func titlePublisherTest(for player: Player) -> AnyPublisher<String?, Never> {
        player.metadataPublisher.map(\.title).eraseToAnyPublisher()
    }

    @Test
    func empty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [nil],
            from: Self.titlePublisherTest(for: player)
        )
    }

    @Test
    func immediatelyAvailableWithoutMetadata() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectAtLeastEqualPublished(
            values: [nil],
            from: Self.titlePublisherTest(for: player)
        )
    }

    @Test
    func availableAfterDelay() async {
        let player = Player(
            item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title"), after: 0.1)
        )
        await expectAtLeastEqualPublished(
            values: [nil, "title"],
            from: Self.titlePublisherTest(for: player)
        )
    }

    @Test
    func immediatelyAvailableWithMetadata() async {
        let player = Player(item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title")))
        await expectAtLeastEqualPublished(
            values: [nil, "title"],
            from: Self.titlePublisherTest(for: player)
        )
    }

    @Test
    func update() async {
        let player = Player(
            item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title1"), updatedWithMetadata: .init(title: "title2"), interval: 0.1)
        )
        await expectAtLeastEqualPublished(
            values: [nil, "title1", "title2"],
            from: Self.titlePublisherTest(for: player)
        )
    }

    @Test
    func networkItemReloading() async {
        let player = Player(item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title1"), after: 0.1))
        await expectAtLeastEqualPublished(
            values: [nil, "title1"],
            from: Self.titlePublisherTest(for: player)
        )
        await expectAtLeastEqualPublished(
            values: [nil, "title2"],
            from: Self.titlePublisherTest(for: player).dropFirst()
        ) {
            player.items = [.playable(url: Stream.onDemand.url, metadata: .init(title: "title2"), after: 0.1)]
        }
    }

    @Test
    func entirePlayback() async {
        let player = Player(item: .playable(url: Stream.shortOnDemand.url, metadata: .init(title: "title")))
        await expectAtLeastEqualPublished(
            values: [nil, "title", nil],
            from: Self.titlePublisherTest(for: player)
        ) {
            player.play()
        }
    }
}
