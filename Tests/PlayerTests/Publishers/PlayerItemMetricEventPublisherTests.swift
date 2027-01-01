//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxExpectations
import PillarboxStreams
import Testing

private struct MockError: Error {}

@MainActor
struct PlayerItemMetricEventPublisherTests {
    @Test
    func playableItemMetricEvent() async {
        let item = PlayerItem.playable(url: Stream.onDemand.url, after: 0.1)
        await expectAtLeastPublished(
            values: [.anyMetadata],
            from: item.metricEventPublisher(),
            to: beSimilar()
        ) {
            PlayerItem.load(for: item.id)
        }
    }

    @Test
    func failingItemMetricEvent() async {
        let item = PlayerItem.failing(with: MockError(), after: 0.1)
        await expectNothingPublished(from: item.metricEventPublisher(), during: .milliseconds(500)) {
            PlayerItem.load(for: item.id)
        }
    }
}
