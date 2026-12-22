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
struct ProgressTrackerRangeTests {
    @Test
    func unbound() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [0...0],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        )
    }

    @Test
    func emptyPlayer() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [0...0],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = Player()
        }
    }

    @Test
    func pausedPlayer() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0...0, 0...1],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = player
        }
    }

    @Test
    func entirePlayback() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.shortOnDemand.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0...0, 0...1, 0...0],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = player
            player.play()
        }
    }

    @Test
    func pausedDvrStream() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        await expectAtLeastEqualPublished(
            values: [0...0, 0...1],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = player
        }
    }

    @Test
    func playerChange() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(progressTracker.range != 0...0)

        await expectAtLeastEqualPublished(
            values: [0...1, 0...0],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = Player()
        }
    }

    @Test
    func playerSetToNil() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(progressTracker.range != 0...0)

        await expectAtLeastEqualPublished(
            values: [0...1, 0...0],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = nil
        }
    }

    @Test
    func boundToPlayerAtSomeTime() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)

        await expectEventually(player.seekableTimeRange != .invalid)
        let time = CMTime(value: 20, timescale: 1)

        await waitUntil { done in
            player.seek(at(time)) { _ in
                done()
            }
        }

        await expectAtLeastEqualPublished(
            values: [0...0, 0...1],
            from: progressTracker.changePublisher(at: \.range)
                .removeDuplicates()
        ) {
            progressTracker.player = player
        }
    }
}
