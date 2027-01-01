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
struct PlayerItemTrackerLifeCycleTests {
    @Test
    func withShortLivedPlayer() async {
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .deinitialized], from: publisher) {
            _ = PlayerItem.simple(
                url: Stream.shortOnDemand.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            )
        }
    }

    @Test
    func itemPlayback() async {
        let player = Player()
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(.simple(
                url: Stream.onDemand.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player.play()
        }
    }

    @Test
    func itemEntirePlayback() async {
        let player = Player()
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents, .disabled], from: publisher) {
            player.append(.simple(
                url: Stream.shortOnDemand.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player.play()
        }
    }

    @Test
    func disableDuringDeinitPlayer() async {
        var player: Player? = Player()
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .disabled], from: publisher) {
            player?.append(.simple(
                url: Stream.shortOnDemand.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player = nil
        }
    }

    @Test
    func networkLoadedItemEntirePlayback() async {
        let player = Player()
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents, .disabled], from: publisher) {
            player.append(.playable(
                url: Stream.shortOnDemand.url,
                after: 1,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player.play()
        }
    }

    @Test
    func failedItem() async {
        let player = Player()
        let publisher = PlayerItemTrackerMock.StatePublisher()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(.simple(
                url: Stream.unavailable.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player.play()
        }
    }

    @Test
    func moveCurrentItem() async {
        let publisher = PlayerItemTrackerMock.StatePublisher()
        let player = Player()
        await expectAtLeastEqualPublished(values: [.initialized, .enabled, .metricEvents, .metricEvents], from: publisher) {
            player.append(.simple(
                url: Stream.onDemand.url,
                trackerAdapters: [PlayerItemTrackerMock.adapter(statePublisher: publisher)]
            ))
            player.play()
        }
        await expectNothingPublished(from: publisher, during: .seconds(1)) {
            player.prepend(.simple(url: Stream.onDemand.url))
        }
    }
}
