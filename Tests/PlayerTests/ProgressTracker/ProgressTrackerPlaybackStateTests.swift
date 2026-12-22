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
struct ProgressTrackerPlaybackStateTests {
    @Test
    func interactionPausesPlayback() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        player.play()
        await expectEventually(player.playbackState, equals: .playing)

        progressTracker.isInteracting = true
        await expectEventually(player.playbackState, equals: .paused)

        progressTracker.isInteracting = false
        await expectEventually(player.playbackState, equals: .playing)
    }

    @Test
    func interactionDoesUpdateAlreadyPausedPlayback() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))
        let item = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(item: item)
        progressTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)

        progressTracker.isInteracting = true
        await expectAlways(player.playbackState == .paused, during: .seconds(1))

        progressTracker.isInteracting = false
        await expectAlways(player.playbackState == .paused, during: .seconds(1))
    }

    @Test
    func transferInteractionBetweenPlayers() async {
        let progressTracker = ProgressTracker(interval: CMTime(value: 1, timescale: 4))

        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let player1 = Player(item: item1)
        progressTracker.player = player1
        player1.play()
        await expectEventually(player1.playbackState, equals: .playing)

        progressTracker.isInteracting = true
        await expectEventually(player1.playbackState, equals: .paused)

        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player2 = Player(item: item2)
        progressTracker.player = player2
        player2.play()
        await expectEventually(player2.playbackState, equals: .playing)

        progressTracker.player = player2
        await expectEventually(player1.playbackState, equals: .playing)
        await expectEventually(player2.playbackState, equals: .paused)
    }
}
