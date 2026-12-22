//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct PlayerItemTrackerSessionTests {
    @Test
    func empty() {
        let player = Player()
        #expect(player.currentSessionIdentifiers(trackedBy: PlayerItemTrackerMock.self).isEmpty)
    }

    @Test
    func sessions() {
        let player = Player(
            item: .simple(
                url: Stream.onDemand.url,
                trackerAdapters: [
                    PlayerItemTrackerMock.adapter(configuration: .init(sessionIdentifier: "A"), mapper: \.self),
                    PlayerItemTrackerMock.adapter(configuration: .init(), mapper: \.self),
                    PlayerItemTrackerMock.adapter(configuration: .init(sessionIdentifier: "B"), mapper: \.self),
                ]
            )
        )
        #expect(player.currentSessionIdentifiers(trackedBy: PlayerItemTrackerMock.self) == ["A", "B"])
    }
}
