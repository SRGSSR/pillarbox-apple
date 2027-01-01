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
struct PlayerItemTrackerMetricPublisherTests {
    @Test
    func emptyPlayer() async {
        let player = Player()
        await expectAtLeastPublished(values: [[]], from: player.metricEventsPublisher, to: beSimilar())
    }

    @Test
    func itemPlayback() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        await expectAtLeastPublished(
            values: [
                [],
                [.anyMetadata],
                [.anyMetadata, .anyAsset],
                [],
            ],
            from: player.metricEventsPublisher,
            to: beSimilar()
        ) {
            player.play()
        }
    }

    @Test
    func itemPlaybackWithMetadataUpdate() async {
        let player = Player(
            item: .playable(
                url: Stream.shortOnDemand.url,
                metadata: .init(title: "title1"),
                after: 0.1,
                updatedWithMetadata: .init(title: "title2")
            )
        )
        await expectAtLeastPublished(
            values: [
                [],
                [.anyMetadata],
                [.anyMetadata, .anyAsset],
                [],
            ],
            from: player.metricEventsPublisher,
            to: beSimilar()
        ) {
            player.play()
        }
    }

    @Test
    func error() async {
        let player = Player(item: .simple(url: Stream.unavailable.url))
        await expectAtLeastPublished(
            values: [
                [],
                [.anyMetadata],
                [.anyMetadata, .anyFailure],
            ],
            from: player.metricEventsPublisher,
            to: beSimilar()
        )
    }

    @Test
    func playlist() async {
        let player = Player(items: [.simple(url: Stream.shortOnDemand.url), .simple(url: Stream.mediumOnDemand.url)])
        await expectAtLeastPublished(
            values: [
                [],
                [.anyMetadata],
                [.anyMetadata, .anyAsset],
                [.anyMetadata, .anyAsset],
            ],
            from: player.metricEventsPublisher,
            to: beSimilar()
        ) {
            player.play()
        }
    }
}
