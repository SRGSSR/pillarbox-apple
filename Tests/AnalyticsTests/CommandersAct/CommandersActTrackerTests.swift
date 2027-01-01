//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxExpectations
import PillarboxPlayer
import PillarboxStreams
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActTrackerTests: CommandersActTestSuite {
    @Test
    func initiallyPlaying() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_position == 0)
            }
        ) {
            player.play()
        }
    }

    @Test
    func initiallyPaused() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))
        await expectNoHits(during: .milliseconds(500)) {
            player.pause()
        }
    }

    @Test
    func pauseDuringPlayback() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        await expectEventually(player.time().seconds > 1)

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_position == 1)
            }
        ) {
            player.pause()
        }
    }

    @Test
    func playbackEnd() async {
        let player = Player(item: .simple(
            url: Stream.mediumOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play(),
            eof { labels in
                #expect(labels.media_position == Int(Stream.mediumOnDemand.duration.seconds))
            }
        ) {
            player.play()
        }
    }

    @Test
    func playbackWithPauseActionAtItemEnd() async {
        let player = Player(item: .simple(
            url: Stream.mediumOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectAtLeastHits(play(), eof()) {
            player.actionAtItemEnd = .pause
            player.play()
        }
    }

    @Test
    func destroyPlayerDuringPlayback() async {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        await expectEventually((player?.time().seconds ?? 0) > 5)

        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_position == 5)
            }
        ) {
            player = nil
        }
    }

    @Test
    func destroyPlayerDuringPlaybackAtNonStandardPlaybackSpeed() async {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        player?.playbackSpeed = 2

        player?.play()
        await expectEventually((player?.time().seconds ?? 0) > 2)

        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_position == 2)
            }
        ) {
            player = nil
        }
    }

    @Test
    func destroyPlayerAfterPlayback() async {
        var player: Player? = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        await expectAtLeastHits(play(), eof()) {
            player?.play()
        }

        await expectNoHits(during: .milliseconds(500)) {
            player = nil
        }
    }

    @Test
    func failure() async {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))
        await expectNoHits(during: .milliseconds(500)) {
            player.play()
        }
    }

    @Test
    func disableTrackingDuringPlayback() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        player.play()
        await expectEventually(player.time().seconds > 5)

        await expectAtLeastHits(stop()) {
            player.isTrackingEnabled = false
        }
    }

    @Test
    func enableTrackingDuringPlayback() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        player.isTrackingEnabled = false

        await expectNoHits(during: .milliseconds(500)) {
            player.play()
        }

        await expectAtLeastHits(play()) {
            player.isTrackingEnabled = true
        }
    }

    @Test
    func enableTrackingAgainWhilePaused() async {
        let player = Player()
        player.append(.simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }
        await expectAtLeastHits(stop()) {
            player.isTrackingEnabled = false
        }

        player.pause()
        await expectEventually(player.playbackState, equals: .paused)

        await expectAtLeastHits(play()) {
            player.isTrackingEnabled = true
            player.play()
        }
    }

    @Test
    func commonLabels() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_player_display == "Pillarbox")
                #expect(labels.media_google_cast == false)
            }
        ) {
            player.play()
        }
    }

    @Test
    func sourceLabels() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(
                    configuration: .init(page: .init(identifier: "page"))
                ) { _ in .test },
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.page_id == "page")
            }
        ) {
            player.play()
        }
    }
}
