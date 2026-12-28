//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Dispatch
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct SpeedTests {
    @Test
    func empty() async {
        let player = Player()
        await expectAlways(player.playbackSpeed == 1, during: .seconds(2))
        await expectAlways(player.playbackSpeedRange == 1...1, during: .seconds(2))
    }

    @Test
    func noSpeedUpdateWhenEmpty() async {
        let player = Player()
        player.playbackSpeed = 2
        await expectAlways(player.playbackSpeed == 1, during: .seconds(2))
        await expectAlways(player.playbackSpeedRange == 1...1, during: .seconds(2))
    }

    @Test
    func onDemand() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.playbackSpeed = 2
        await expectEventually(player.playbackSpeed, equals: 2)
        await expectEventually(player.playbackSpeedRange, equals: 0.1...2)
    }

    @Test
    func dvr() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        player.playbackSpeed = 0.5
        await expectEventually(player.playbackSpeed, equals: 0.5)
        await expectEventually(player.playbackSpeedRange, equals: 0.1...1)
    }

    @Test
    func live() async {
        let player = Player(item: .simple(url: Stream.live.url))
        player.playbackSpeed = 2
        await expectAlways(player.playbackSpeed == 1, during: .seconds(2))
        await expectAlways(player.playbackSpeedRange == 1...1, during: .seconds(2))
    }

    @Test
    func dvrInThePast() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectEventually(player.seekableTimeRange != .invalid)
        await player.seek(at(.init(value: 1, timescale: 1)))

        await expectEventually(player.playbackSpeedRange, equals: 0.1...2)
        player.playbackSpeed = 2
        await expectEventually(player.playbackSpeed, equals: 2)
    }

    @Test
    func playlistOnDemandToLive() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.live.url)
        let player = Player(items: [item1, item2])

        player.playbackSpeed = 2
        await expectEventually(player.playbackSpeed, equals: 2)

        player.advanceToNextItem()
        await expectEventually(player.playbackSpeed, equals: 1)
        await expectEventually(player.playbackSpeedRange, equals: 1...1)
    }

    @Test
    func playlistOnDemandToOnDemand() async {
        let item1 = PlayerItem.simple(url: Stream.onDemand.url)
        let item2 = PlayerItem.simple(url: Stream.onDemand.url)
        let player = Player(items: [item1, item2])
        player.playbackSpeed = 2
        await expectEventually(player.playbackSpeed, equals: 2)

        player.advanceToNextItem()
        await expectEventually(player.playbackSpeed, equals: 2)
        await expectEventually(player.playbackSpeedRange, equals: 0.1...2)
    }

    @Test
    func speedUpdateWhenStartingPlayback() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectAtLeastEqualPublished(
            values: [1, 0.5],
            from: player.changePublisher(at: \.playbackSpeed).removeDuplicates()
        ) {
            player.playbackSpeed = 0.5
        }
    }

    @Test
    func speedRangeUpdateWhenStartingPlayback() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        await expectAtLeastEqualPublished(
            values: [1...1, 0.1...1],
            from: player.changePublisher(at: \.playbackSpeedRange).removeDuplicates()
        ) {
            player.playbackSpeed = 0.5
        }
    }

    @Test
    func speedUpdateWhenApproachingLiveEdge() async {
        let player = Player(item: .simple(url: Stream.dvr.url))
        player.play()
        await expectEventually(player.seekableTimeRange != .invalid)
        await player.seek(at(.init(value: 10, timescale: 1)))

        player.playbackSpeed = 2
        await expectEventually(player.playbackSpeed, equals: 2)
        await expectEventually(player.playbackSpeedRange, equals: 0.1...2)

        await expectEventually(player.playbackSpeed, equals: 1)
        await expectEventually(player.playbackSpeedRange, equals: 0.1...1)
    }

    @Test
    func playlistEnd() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.playbackSpeed = 2
        player.play()
        await expectEventually(player.currentItem == nil)

        await expectEventually(player.playbackSpeed, equals: 1)
        await expectEventually(player.playbackSpeedRange, equals: 1...1)
    }

    @Test
    func itemAppendMustStartAtCurrentSpeed() async {
        let player = Player()
        player.playbackSpeed = 2
        player.append(.simple(url: Stream.onDemand.url))
        await expectEventually(player.playbackSpeed, equals: 2)
    }

    @Test
    func initialSpeedMustSetRate() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.playbackSpeed = 2
        player.play()
        await expectEventually(player.queuePlayer.defaultRate, equals: 2)
        await expectEventually(player.queuePlayer.rate, equals: 2)
    }

    @Test
    func speedUpdateMustUpdateRate() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        player.play()
        await expectEventually(player.playbackState, equals: .playing)

        player.playbackSpeed = 2
        await expectEventually(player.queuePlayer.defaultRate, equals: 2)
        await expectEventually(player.queuePlayer.rate, equals: 2)
    }

    @Test
    func speedUpdateWhilePausedMustUpdateRate() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.playbackState, equals: .paused)

        player.playbackSpeed = 2
        player.play()

        await expectEventually(player.queuePlayer.defaultRate, equals: 2)
        await expectEventually(player.queuePlayer.rate, equals: 2)
    }

    @Test
    func speedUpdateMustNotResumePlayback() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.playbackState, equals: .paused)
        player.playbackSpeed = 2
        await expectAlways(player.playbackState == .paused, during: .seconds(2))
    }

    @Test
    func playMustNotResetSpeed() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        player.playbackSpeed = 2
        player.play()
        await expectEventually(player.playbackSpeed, equals: 2)
    }

    @Test
    func rateChangeMustNotUpdatePlaybackSpeedOutsideAVPlayerViewController() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        player.queuePlayer.rate = 2
        await expectAlways(player.playbackSpeed == 1, during: .seconds(2))
    }

    @Test
    func defaultRateChangeInBackground() async {
        let player = Player(item: .simple(url: Stream.onDemand.url))
        await expectEventually(player.streamType, equals: .onDemand)
        let queuePlayer = player.queuePlayer
        DispatchQueue.global().async {
            queuePlayer.defaultRate = 1.5
        }
        await expectEventually(player.playbackSpeed, equals: 1.5)
    }

    @Test
    func noDesiredUpdateIsIgnored() async {
        let player = Player()
        await expectAtLeastEqualPublished(values: [
            .value(1),
            .value(2),
            .value(2),
        ], from: player.desiredPlaybackSpeedUpdatePublisher()) {
            player.playbackSpeed = 1
            player.playbackSpeed = 2
            player.playbackSpeed = 2
        }
    }
}
