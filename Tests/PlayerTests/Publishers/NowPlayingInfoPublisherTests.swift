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

@MainActor
struct NowPlayingInfoPublisherTests {
    private static func nowPlayingInfoPublisher(for player: Player) -> AnyPublisher<NowPlaying.Info, Never> {
        player.nowPlayingPublisher()
            .map(\.info)
            .removeDuplicates(by: beSimilar())
            .eraseToAnyPublisher()
    }

    @Test
    func inactive() async {
        let player = Player(item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title")))
        await expectAtLeastPublished(
            values: [[:]],
            from: Self.nowPlayingInfoPublisher(for: player),
            to: beSimilar()
        )
    }

    @Test
    func toggleActive() async {
        let player = Player(item: .playable(url: Stream.onDemand.url, metadata: .init(title: "title")))
        await expectAtLeastPublished(
            values: [[:], ["title": ""], ["title": "title"]],
            from: Self.nowPlayingInfoPublisher(for: player),
            to: beSimilar()
        ) {
            player.isActive = true
        }

        await expectAtLeastPublished(
            values: [[:]],
            from: Self.nowPlayingInfoPublisher(for: player).dropFirst(),
            to: beSimilar()
        ) {
            player.isActive = false
        }
    }

    @Test
    func playerError() async {
        let player = Player(item: .playable(url: Stream.unavailable.url, metadata: .init(title: "title")))
        await expectAtLeastPublished(
            values: [[:], ["title": ""], ["title": "title"], [:]],
            from: Self.nowPlayingInfoPublisher(for: player),
            to: beSimilar()
        ) {
            player.isActive = true
            player.play()
        }
    }
}
