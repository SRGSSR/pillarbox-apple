//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct MetricsCollectorTests {
    @Test
    func unbound() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [[]],
            from: metricsCollector.$metrics
                .map { $0.compactMap(\.uri) }
                .removeDuplicates()
        )
    }

    @Test
    func emptyPlayer() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [[]],
            from: metricsCollector.$metrics
                .map { $0.compactMap(\.uri) }
                .removeDuplicates()
        ) {
            metricsCollector.player = Player()
        }
    }

    @Test
    func pausedPlayer() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [[]],
            from: metricsCollector.$metrics
                .map { $0.compactMap(\.uri) }
                .removeDuplicates()
        ) {
            metricsCollector.player = player
        }
    }

    @Test
    func playback() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [[], [Stream.onDemand.url.absoluteString]],
            from: metricsCollector.$metrics
                .map { $0.compactMap(\.uri) }
                .removeDuplicates()
        ) {
            metricsCollector.player = player
            player.play()
        }
    }

    @Test
    func playerSetToNil() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        metricsCollector.player = player
        player.play()
        await expectEventually(!metricsCollector.metrics.isEmpty)

        metricsCollector.player = nil
        #expect(metricsCollector.metrics.isEmpty)
    }
}
