//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Combine
import PillarboxExpectations
import PillarboxStreams
import Testing

/// A tracker which publishes whether metadata updates are received on its queue.
private final class QueueTracker: PlayerItemTracker {
    typealias QueuePublisher = PassthroughSubject<Bool, Never>

    private static let key = DispatchSpecificKey<ObjectIdentifier>()

    private let publisher: QueuePublisher
    private let queue: DispatchQueue

    init(configuration: QueuePublisher, queue: DispatchQueue) {
        self.publisher = configuration
        self.queue = queue
        queue.setSpecific(key: Self.key, value: ObjectIdentifier(queue))
    }

    func enable(for player: AVPlayer) {}

    func updateMetadata(to metadata: PlayerMetadata) {
        publisher.send(DispatchQueue.getSpecific(key: Self.key) == ObjectIdentifier(queue))
    }

    func updateProperties(to properties: TrackerProperties) {}

    func updateMetricEvents(to events: [MetricEvent]) {}

    func disable(with properties: TrackerProperties) {}
}

@MainActor
struct PlayerItemTrackerUpdateTests {
    @Test
    func metadataIsUpdatedOnTrackerQueue() async {
        let publisher = QueueTracker.QueuePublisher()
        let player = Player()
        let item = PlayerItem.simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                QueueTracker.adapter(configuration: publisher, mapper: \.self)
            ]
        )
        await expectAtLeastEqualPublished(values: [true], from: publisher) {
            player.append(item)
        }
    }

    @Test
    func metadata() async {
        let player = Player()
        let publisher = TrackerUpdateMock.StatePublisher()
        let item = PlayerItem.simple(
            url: Stream.shortOnDemand.url,
            metadata: PlayerMetadata(title: "title"),
            trackerAdapters: [
                TrackerUpdateMock.adapter(statePublisher: publisher)
            ]
        )
        await expectAtLeastEqualPublished(
            values: [
                .updatedMetadata(.init(title: "title")),
                .enabled,
                .updatedProperties,
                .disabled,
            ],
            from: publisher.removeDuplicates()
        ) {
            player.append(item)
            player.play()
        }
    }

    @Test
    func metadataUpdate() async {
        let player = Player()
        let publisher = TrackerUpdateMock.StatePublisher()
        let item = PlayerItem.playable(
            url: Stream.shortOnDemand.url,
            metadata: .init(title: "title1"),
            updatedWithMetadata: .init(title: "title2"),
            interval: 1,
            trackerAdapters: [
                TrackerUpdateMock.adapter(statePublisher: publisher)
            ]
        )
        await expectAtLeastEqualPublished(
            values: [
                .updatedMetadata(.init(title: "title1")),
                .enabled,
                .updatedProperties,
                .updatedMetadata(.init(title: "title2")),
                .updatedProperties,
                .disabled,
            ],
            from: publisher.removeDuplicates()
        ) {
            player.append(item)
            player.play()
        }
    }
}
