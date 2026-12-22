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

@MainActor
struct AVPlayerPeriodicTimePublisherTests {
    @Test
    func empty() async {
        let player = AVPlayer()
        await expectAtLeastPublished(
            values: [.invalid],
            from: Publishers.PeriodicTimePublisher(
                for: player,
                interval: CMTimeMake(value: 1, timescale: 10)
            ),
            to: beClose(within: 0.1)
        )
    }

    @Test
    func playback() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastPublished(
            values: [
                .zero,
                CMTimeMake(value: 1, timescale: 10),
                CMTimeMake(value: 2, timescale: 10),
                CMTimeMake(value: 3, timescale: 10),
            ],
            from: Publishers.PeriodicTimePublisher(
                for: player,
                interval: CMTimeMake(value: 1, timescale: 10)
            ),
            to: beClose(within: 0.1)
        ) {
            player.play()
        }
    }

    @Test
    func initiallyPaused() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastPublished(
            values: [.zero],
            from: Publishers.PeriodicTimePublisher(
                for: player,
                interval: CMTimeMake(value: 1, timescale: 10)
            ),
            to: beClose(within: 0.1)
        )
    }

    @Test
    func deallocation() {
        var player: AVPlayer? = .init()
        _ = Publishers.PeriodicTimePublisher(
            for: player!,
            interval: CMTime(value: 1, timescale: 1)
        )

        weak let weakPlayer = player
        autoreleasepool {
            player = nil
        }
        #expect(weakPlayer == nil)
    }
}
