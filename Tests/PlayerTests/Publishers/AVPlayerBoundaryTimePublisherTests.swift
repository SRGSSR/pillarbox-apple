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
struct AVPlayerBoundaryTimePublisherTests {
    @Test
    func empty() async {
        let player = AVPlayer()
        await expectNothingPublished(
            from: Publishers.BoundaryTimePublisher(
                for: player,
                times: [CMTimeMake(value: 1, timescale: 2)]
            ),
            during: .seconds(2)
        )
    }

    @Test
    func noPlayback() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(
            from: Publishers.BoundaryTimePublisher(
                for: player,
                times: [CMTimeMake(value: 1, timescale: 2)]
            ),
            during: .seconds(2)
        )
    }

    @Test
    func playback() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectAtLeastEqualPublished(
            values: [
                "tick", "tick"
            ],
            from: Publishers.BoundaryTimePublisher(
                for: player,
                times: [
                    CMTimeMake(value: 1, timescale: 2),
                    CMTimeMake(value: 2, timescale: 2),
                ]
            )
            .map { "tick" }
        ) {
            player.play()
        }
    }

    @Test
    func deallocation() {
        var player: AVPlayer? = .init()
        _ = Publishers.BoundaryTimePublisher(
            for: player!,
            times: [
                CMTimeMake(value: 1, timescale: 2)
            ]
        )

        weak let weakPlayer = player
        autoreleasepool {
            player = nil
        }
        #expect(weakPlayer == nil)
    }
}
