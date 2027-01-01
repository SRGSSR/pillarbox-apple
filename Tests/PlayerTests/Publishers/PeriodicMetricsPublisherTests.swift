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

private struct MockError: Error {}

@MainActor
struct PeriodicMetricsPublisherTests {
    @Test
    func empty() async {
        let player = Player()
        await expectAtLeastEqualPublished(
            values: [0],
            from: player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 4)).map(\.count)
        )
    }

    @Test
    func playback() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0, 1, 2],
            from: player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 4)).map(\.count)
        ) {
            player.play()
        }
    }

    @Test
    func playlist() async {
        let item1 = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let item2 = PlayerItem.simple(url: Stream.mediumOnDemand.url)
        let player = Player(items: [item1, item2])
        let publisher = player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 1)).map(\.count)
        await expectAtLeastEqualPublished(values: [0, 1, 0, 1], from: publisher) {
            player.play()
        }
    }

    @Test
    func noMetricsForLiveMp3() async {
        let player = Player(item: .simple(url: Stream.liveMp3.url))
        let publisher = player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 4)).map(\.count)
        await expectAtLeastEqualPublished(values: [0], from: publisher) {
            player.play()
        }
    }

    @Test
    func limit() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0, 1, 2, 2, 2, 2],
            from: player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 4), limit: 2).map(\.count)
        ) {
            player.play()
        }
    }

    @Test
    func failure() async {
        let item = PlayerItem.failing(with: MockError(), after: 0.1)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0],
            from: player.periodicMetricsPublisher(forInterval: .init(value: 1, timescale: 4)).map(\.count)
        )
    }
}
