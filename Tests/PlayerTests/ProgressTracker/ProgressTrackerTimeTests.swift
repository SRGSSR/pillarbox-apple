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
struct ProgressTrackerTimeTests {
    @Test
    func unbound() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [.invalid],
            from: progressTracker.changePublisher(at: \.time)
                .removeDuplicates()
        )
    }

    @Test
    func emptyPlayer() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [.invalid],
            from: progressTracker.changePublisher(at: \.time)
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
            values: [.invalid, .zero],
            from: progressTracker.changePublisher(at: \.time)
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
        await expectAtLeastPublished(
            values: [
                .invalid,
                .zero,
                CMTime(value: 1, timescale: 4),
                CMTime(value: 1, timescale: 2),
                CMTime(value: 3, timescale: 4),
                CMTime(value: 1, timescale: 1),
                .invalid,
            ],
            from: progressTracker.changePublisher(at: \.time)
                .removeDuplicates(),
            to: beClose(within: 0.1)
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
        await expectAtLeastPublished(
            values: [
                .invalid,
                CMTime(value: 17, timescale: 1),
                CMTime(value: 17, timescale: 1),
                CMTime(value: 17, timescale: 1),
                CMTime(value: 17, timescale: 1),
                CMTime(value: 17, timescale: 1),
            ],
            from: progressTracker.changePublisher(at: \.time)
                .removeDuplicates(),
            to: beClose(within: 0.1)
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
        await expectEventually(progressTracker.time != .invalid)

        let time = progressTracker.time
        await expectAtLeastEqualPublished(
            values: [time, .invalid],
            from: progressTracker.changePublisher(at: \.time)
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
        await expectEventually(progressTracker.time != .invalid)

        let time = progressTracker.time
        await expectAtLeastEqualPublished(
            values: [time, .invalid],
            from: progressTracker.changePublisher(at: \.time)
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

        await expectAtLeastPublished(
            values: [.invalid, time],
            from: progressTracker.changePublisher(at: \.time)
                .removeDuplicates(),
            to: beClose(within: 0.1)
        ) {
            progressTracker.player = player
        }
    }
}
