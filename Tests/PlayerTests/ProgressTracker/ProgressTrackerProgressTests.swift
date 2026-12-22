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
struct ProgressTrackerProgressTests {
    @Test
    func unbound() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [0],
            from: progressTracker.changePublisher(at: \.progress)
                .removeDuplicates()
        )
    }

    @Test
    func emptyPlayer() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        await expectAtLeastEqualPublished(
            values: [0],
            from: progressTracker.changePublisher(at: \.progress)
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
            values: [0],
            from: progressTracker.changePublisher(at: \.progress)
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
            values: [0, 0.25, 0.5, 0.75, 1, 0],
            from: progressTracker.changePublisher(at: \.progress)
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
            values: [0, 1, 0.95, 0.9, 0.85, 0.8],
            from: progressTracker.changePublisher(at: \.progress)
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
        await expectEventually(progressTracker.progress != 0)

        let progress = progressTracker.progress
        await expectAtLeastEqualPublished(
            values: [progress, 0],
            from: progressTracker.changePublisher(at: \.progress)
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
        await expectEventually(progressTracker.progress != 0)

        let progress = progressTracker.progress
        await expectAtLeastEqualPublished(
            values: [progress, 0],
            from: progressTracker.changePublisher(at: \.progress)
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

        let progress = Float(20.0 / Stream.onDemand.duration.seconds)
        await expectAtLeastPublished(
            values: [0, progress],
            from: progressTracker.changePublisher(at: \.progress)
                .removeDuplicates(),
            to: beClose(within: 0.1)
        ) {
            progressTracker.player = player
        }
    }

    @Test
    func interactingProgressStabilityWithDvrStream() async {
        let progressTracker = ProgressTracker(
            interval: CMTime(value: 1, timescale: 4),
            seekBehavior: .optimal
        )
        let item = PlayerItem.simple(url: Stream.dvr.url)
        let player = Player(item: item)
        progressTracker.player = player
        await expectEventually(progressTracker.range, equals: 0...1)

        progressTracker.isInteracting = true
        progressTracker.progress = 0.5
        await expectAlways(abs(progressTracker.progress - 1) > 0.1, during: .seconds(2))
    }

    @Test
    func progressForTimeInTimeRange() {
        let timeRange = CMTimeRange(start: .zero, end: .init(value: 10, timescale: 1))
        #expect(ProgressTracker.progress(for: .init(value: 5, timescale: 1), in: timeRange) == 0.5)
        #expect(ProgressTracker.progress(for: .init(value: 15, timescale: 1), in: timeRange) == 1.5)
    }

    @Test
    func validProgressInRange() {
        #expect(ProgressTracker.validProgress(nil, in: 0...1) == 0)
        #expect(ProgressTracker.validProgress(0.5, in: 0...1) == 0.5)
        #expect(ProgressTracker.validProgress(1.5, in: 0...1) == 1)
    }

    @Test
    func timeForProgressInTimeRange() {
        let timeRange = CMTimeRange(start: .zero, end: .init(value: 10, timescale: 1))
        #expect(ProgressTracker.time(forProgress: 0.5, in: timeRange) == CMTime(value: 5, timescale: 1))
        #expect(ProgressTracker.time(forProgress: 1.5, in: timeRange) == CMTime(value: 15, timescale: 1))
    }
}
