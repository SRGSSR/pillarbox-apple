//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Combine
import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ProgressTrackerSeekBehaviorTests {
    private func isSeekingPublisher(for player: Player) -> AnyPublisher<Bool, Never> {
        player.propertiesPublisher
            .slice(at: \.isSeeking)
            .eraseToAnyPublisher()
    }

    @Test
    func immediateSeek() async {
        let progressTracker = ProgressTracker(
            interval: CMTime(value: 1, timescale: 4),
            seekBehavior: .optimal
        )
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        await expectEventually(progressTracker.range, equals: 0...1)

        await expectAtLeastEqualPublished(
            values: [false, true, false],
            from: isSeekingPublisher(for: player)
        ) {
            progressTracker.isInteracting = true
            progressTracker.progress = 0.5
        }
        #expect(progressTracker.progress == 0.5)
    }

    @Test
    func deferredSeek() async {
        let progressTracker = ProgressTracker(
            interval: CMTime(value: 1, timescale: 4),
            seekBehavior: .deferred
        )
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        await expectEventually(progressTracker.range, equals: 0...1)

        await expectAtLeastEqualPublished(
            values: [false],
            from: isSeekingPublisher(for: player)
        ) {
            progressTracker.isInteracting = true
            progressTracker.progress = 0.5
        }

        await expectAtLeastEqualPublished(
            values: [true, false],
            from: isSeekingPublisher(for: player).dropFirst()
        ) {
            progressTracker.isInteracting = false
        }
        await expectEventually(progressTracker.progress, equals: 0.5)
    }
}
