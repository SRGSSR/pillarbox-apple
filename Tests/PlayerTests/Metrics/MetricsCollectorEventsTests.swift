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

@MainActor
struct MetricsCollectorEventsTests {
    @Test
    func unbound() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        await expectAlways(metricsCollector.metricEvents.isEmpty, during: .milliseconds(500))
    }

    @Test
    func emptyPlayer() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        metricsCollector.player = Player()
        await expectAlways(metricsCollector.metricEvents.isEmpty, during: .milliseconds(500))
    }

    @Test
    func pausedPlayer() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        let player = Player(item: .simple(url: Stream.onDemand.url))
        metricsCollector.player = player
        await expectEventually(!metricsCollector.metricEvents.isEmpty)
    }

    @Test
    func playerSetToNil() async {
        let metricsCollector = MetricsCollector(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        metricsCollector.player = player
        player.play()
        await expectEventually(!metricsCollector.metricEvents.isEmpty)

        metricsCollector.player = nil
        #expect(metricsCollector.metricEvents.isEmpty)
    }
}
