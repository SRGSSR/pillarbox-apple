//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import Nimble
import PillarboxPlayer
import PillarboxStreams

@MainActor
final class CommandersActTrackerTests: CommandersActTestCase {
    func testInitiallyPlaying() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        expectAtLeastHits(
            play { labels in
                expect(labels.media_position).to(equal(0))
            }
        ) {
            player.play()
        }
    }

    func testInitiallyPaused() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))
        expectNoHits(during: .milliseconds(500)) {
            player.pause()
        }
    }

    func testPauseDuringPlayback() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        expect(player.time().seconds).toEventually(beGreaterThan(1))

        expectAtLeastHits(
            pause { labels in
                expect(labels.media_position).to(equal(1))
            }
        ) {
            player.pause()
        }
    }

    func testPlaybackEnd() {
        let player = Player(item: .simple(
            url: Stream.mediumOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        expectAtLeastHits(
            play(),
            eof { labels in
                expect(labels.media_position).to(equal(Int(Stream.mediumOnDemand.duration.seconds)))
            }
        ) {
            player.play()
        }
    }

    func testPlaybackWithPauseActionAtItemEnd() {
        let player = Player(item: .simple(
            url: Stream.mediumOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        expectAtLeastHits(play(), eof()) {
            player.actionAtItemEnd = .pause
            player.play()
        }
    }

    func testDestroyPlayerDuringPlayback() {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        expect(player?.time().seconds).toEventually(beGreaterThan(5))

        expectAtLeastHits(
            stop { labels in
                expect(labels.media_position).to(equal(5))
            }
        ) {
            player = nil
        }
    }

    func testDestroyPlayerDuringPlaybackAtNonStandardPlaybackSpeed() {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        player?.playbackSpeed = 2

        player?.play()
        expect(player?.time().seconds).toEventually(beGreaterThan(2))

        expectAtLeastHits(
            stop { labels in
                expect(labels.media_position).to(equal(2))
            }
        ) {
            player = nil
        }
    }

    func testDestroyPlayerAfterPlayback() {
        var player: Player? = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        expectAtLeastHits(play(), eof()) {
            player?.play()
        }

        expectNoHits(during: .milliseconds(500)) {
            player = nil
        }
    }

    func testFailure() {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))
        expectNoHits(during: .milliseconds(500)) {
            player.play()
        }
    }

    func testDisableTrackingDuringPlayback() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        player.play()
        expect(player.time().seconds).toEventually(beGreaterThan(5))

        expectAtLeastHits(stop()) {
            player.isTrackingEnabled = false
        }
    }

    func testEnableTrackingDuringPlayback() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        player.isTrackingEnabled = false

        expectNoHits(during: .milliseconds(500)) {
            player.play()
        }

        expectAtLeastHits(play()) {
            player.isTrackingEnabled = true
        }
    }

    func testEnableTrackingAgainWhilePaused() {
        let player = Player()
        player.append(.simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in [:] }
            ]
        ))

        expectAtLeastHits(play()) {
            player.play()
        }
        expectAtLeastHits(stop()) {
            player.isTrackingEnabled = false
        }

        player.pause()
        expect(player.playbackState).toEventually(equal(.paused))

        expectAtLeastHits(play()) {
            player.isTrackingEnabled = true
            player.play()
        }
    }

    func testCommonLabels() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        expectAtLeastHits(
            play { labels in
                expect(labels.media_player_display).to(equal("Pillarbox"))
                expect(labels.media_google_cast).to(beFalse())
            }
        ) {
            player.play()
        }
    }

    func testSourceLabels() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(
                    configuration: .init(page: .init(identifier: "page"))
                ) { _ in .test },
            ]
        ))
        expectAtLeastHits(
            play { labels in
                expect(labels.page_id).to(equal("page"))
            }
        ) {
            player.play()
        }
    }
}
