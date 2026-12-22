//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxCircumspect
import PillarboxStreams

@MainActor
final class PlayerItemTrackerUpdateTests: TestCase {
    func testMetadata() {
        let player = Player()
        let publisher = TrackerUpdateMock.StatePublisher()
        let item = PlayerItem.simple(
            url: Stream.shortOnDemand.url,
            metadata: PlayerMetadata(title: "title"),
            trackerAdapters: [
                TrackerUpdateMock.adapter(statePublisher: publisher)
            ]
        )
        expectAtLeastEqualPublished(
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

    func testMetadataUpdate() {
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
        expectAtLeastEqualPublished(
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
