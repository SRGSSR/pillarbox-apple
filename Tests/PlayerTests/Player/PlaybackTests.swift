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
struct PlaybackTests {
    private func playbackStatePublisher(for player: Player) -> AnyPublisher<PlaybackState, Never> {
        player.propertiesPublisher
            .slice(at: \.playbackState)
            .eraseToAnyPublisher()
    }

    @Test
    func hls() async {
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [.idle, .paused],
            from: playbackStatePublisher(for: player)
        )
    }

    @Test
    func mp3() async {
        let item = PlayerItem.simple(url: Stream.bundledMp3.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [.idle, .paused],
            from: playbackStatePublisher(for: player)
        )
    }

    @Test
    func unknown() async {
        let item = PlayerItem.simple(url: Stream.unavailable.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [.idle],
            from: playbackStatePublisher(for: player)
        )
    }
}
