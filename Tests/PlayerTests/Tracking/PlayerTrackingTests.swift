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
struct PlayerTrackingTests {
    @Test
    func trackingDisabled() async {
        let player = Player()
        player.isTrackingEnabled = false
        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized], from: publisher) {
            player.append(
                .simple(
                    url: Stream.shortOnDemand.url,
                    trackerAdapters: [
                        PlayerItemTrackerMock.adapter(statePublisher: publisher)
                    ]
                )
            )
            player.play()
        }
    }

    @Test
    func trackingEnabledDuringPlayback() async {
        let player = Player()
        player.isTrackingEnabled = false

        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized], from: publisher) {
            player.append(
                .simple(
                    url: Stream.shortOnDemand.url,
                    trackerAdapters: [
                        PlayerItemTrackerMock.adapter(statePublisher: publisher)
                    ]
                )
            )
        }

        await expectAtLeastEqualPublished(
            values: [.enabled, .metricEvents, .metricEvents, .disabled],
            from: publisher
        ) {
            player.isTrackingEnabled = true
            player.play()
        }
    }

    @Test
    func trackingDisabledDuringPlayback() async {
        let player = Player()
        player.isTrackingEnabled = true

        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(
                .simple(
                    url: Stream.shortOnDemand.url,
                    trackerAdapters: [
                        PlayerItemTrackerMock.adapter(statePublisher: publisher)
                    ]
                )
            )
        }

        await expectAtLeastEqualPublished(
            values: [.disabled],
            from: publisher
        ) {
            player.isTrackingEnabled = false
            player.play()
        }
    }

    @Test
    func trackingEnabledTwice() async {
        let player = Player()
        player.isTrackingEnabled = true

        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(.simple(url: Stream.shortOnDemand.url, trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]))
            player.isTrackingEnabled = true
        }
    }

    @Test
    func mandatoryTracker() async {
        let player = Player()
        player.isTrackingEnabled = false

        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(
                .simple(
                    url: Stream.shortOnDemand.url,
                    trackerAdapters: [
                        PlayerItemTrackerMock.adapter(statePublisher: publisher, behavior: .mandatory)
                    ]
                )
            )
        }
    }

    @Test
    func enablingTrackingMustNotEmitMetricEventsAgainForMandatoryTracker() async {
        let player = Player()
        player.isTrackingEnabled = false

        let publisher = PlayerItemTrackerMock.StatePublisher()

        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(
                .simple(
                    url: Stream.onDemand.url,
                    trackerAdapters: [
                        PlayerItemTrackerMock.adapter(statePublisher: publisher, behavior: .mandatory)
                    ]
                )
            )
        }

        await expectNothingPublished(from: publisher, during: .seconds(1)) {
            player.isTrackingEnabled = true
        }
    }
}
