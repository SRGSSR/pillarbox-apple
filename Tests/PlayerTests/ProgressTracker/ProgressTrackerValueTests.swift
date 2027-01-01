//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct ProgressTrackerValueTests {
    @Test
    func progressValueInRange() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(progressTracker.range != 0...0)
        progressTracker.progress = 0.5
        expectClose(progressTracker.progress, to: 0.5, within: 0.1)
    }

    @Test
    func progressValueBelowZero() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(progressTracker.range != 0...0)
        progressTracker.progress = -10
        expectClose(progressTracker.progress, to: 0, within: 0.1)
    }

    @Test
    func progressValueAboveOne() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(progressTracker.range != 0...0)
        progressTracker.progress = 10
        expectClose(progressTracker.progress, to: 1, within: 0.1)
    }

    @Test
    func cannotChangeProgressWhenUnavailable() {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let player = Player()
        progressTracker.player = player
        #expect(progressTracker.isProgressAvailable == false)
        expectClose(progressTracker.progress, to: 0, within: 0.1)
        progressTracker.progress = 0.5
        expectClose(progressTracker.progress, to: 0, within: 0.1)
    }
}
