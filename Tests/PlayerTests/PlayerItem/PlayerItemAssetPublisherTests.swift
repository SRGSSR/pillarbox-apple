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
struct PlayerItemAssetPublisherTests {
    @Test
    func noLoad() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        await expectAtLeastPublished(
            values: [.loading()],
            from: item.$content.map(\.resource),
            to: beSimilar()
        )
    }

    @Test
    func load() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        await expectAtLeastPublished(
            values: [.loading(), .simple(url: Stream.onDemand.url)],
            from: item.$content.map(\.resource),
            to: beSimilar()
        ) {
            PlayerItem.load(for: item.id)
        }
    }

    @Test
    func reload() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        await expectAtLeastPublished(
            values: [.loading(), .simple(url: Stream.onDemand.url)],
            from: item.$content.map(\.resource),
            to: beSimilar()
        ) {
            PlayerItem.load(for: item.id)
        }

        await expectAtLeastPublished(
            values: [.simple(url: Stream.onDemand.url)],
            from: item.$content.map(\.resource),
            to: beSimilar()
        ) {
            PlayerItem.reload(for: item.id)
        }
    }
}
