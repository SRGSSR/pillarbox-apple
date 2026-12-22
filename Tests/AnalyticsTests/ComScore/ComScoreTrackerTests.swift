//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import CoreMedia
import PillarboxExpectations
import PillarboxPlayer
import PillarboxStreams
import Testing

// Testing comScore end events is a bit tricky:
//   1. Apparently comScore will never emit events if a play event is followed by an end event within ~5 seconds. For
//      this reason all tests checking end events must wait ~5 seconds after a play event.
//   2. End events are emitted automatically to close a session when the `SCORStreamingAnalytics` is destroyed. Since
//      we are not notifying the end event ourselves in such cases we cannot customize the end event labels directly.
//      Fortunately we can customize them indirectly, though, since the end event inherits labels from a former event.
//      Thus, to test end events resulting from tracker deallocation we need to have another event sent within the same
//      expectation first so that the end event is provided a listener identifier.
@MainActor
@Suite(.serialized, .analytics)
// swiftlint:disable:next attributes type_body_length
struct ComScoreTrackerTests: ComScoreTestSuite {
    @Test
    func globals() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_mp == "Pillarbox")
                #expect(labels.ns_st_mv == PackageInfo.version)
                #expect(labels.cs_ucfr?.isEmpty == true)
            }
        ) {
            player.play()
        }
    }

    @Test
    func labelsMerging() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in
                    ["cs_ucfr": "tracker"]
                },
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_mp == "Pillarbox")
                #expect(labels.ns_st_mv == PackageInfo.version)
                #expect(labels.cs_ucfr == "tracker")
            }
        ) {
            player.play()
        }
    }

    @Test
    func initiallyPlaying() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                expectClose(labels.ns_st_po, to: 0, within: 2)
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
                ComScoreTracker.adapter { _ in .test }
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        player.play()
        await expectEventually(player.time().seconds > 1)

        await expectAtLeastHits(
            pause { labels in
                expectClose(labels.ns_st_po, to: 1, within: 0.5)
            }
        ) {
            player.pause()
        }
    }

    @Test
    func playbackEnd() async {
        let player = Player(item: .simple(
            // See 1. at the top of this file.
            url: Stream.mediumOnDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play(),
            end { labels in
                expectClose(labels.ns_st_po, to: Stream.mediumOnDemand.duration.seconds, within: 0.5)
            }
        ) {
            player.play()
        }
    }

    @Test
    func destroyPlayerDuringPlayback() async {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play(),
            end { labels in
                expectClose(labels.ns_st_po, to: 5, within: 0.5)
            }
        ) {
            // See 2. at the top of this file.
            player?.play()
            // See 1. at the top of this file.
            await expectEventually((player?.time().seconds ?? 0) > 5)
            player = nil
        }
    }

    @Test
    func failure() async {
        let player = Player(item: .simple(
            url: Stream.unavailable.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(play(), end()) {
            // See 2. at the top of this file.
            player.play()
            // See 1. at the top of this file.
            await expectEventually(player.time().seconds > 5)
            player.isTrackingEnabled = false
        }
    }

    @Test
    func enableTrackingDuringPlayback() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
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
    func initialPlaybackRate() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_rt == 200)
            }
        ) {
            player.playbackSpeed = 2
            player.play()
        }
    }

    @Test
    func onDemandStartAtGivenPosition() async {
        let item = PlayerItem.simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        )
        let player = Player(item: item)
        await expectAtLeastHits(
            play { labels in
                expectClose(labels.ns_st_po, to: 100, within: 5)
            }
        ) {
            player.resume(at(.init(value: 100, timescale: 1)), in: item)
            player.play()
        }
    }

    @Test
    func replay() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        var ns_st_id: String?
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                ns_st_id = labels.ns_st_id
            },
            end()
        ) {
            player.play()
        }
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                #expect(labels.ns_st_id != ns_st_id)
            }
        ) {
            player.replay()
        }
    }

    @Test
    func replayAfterPauseActionAtItemEnd() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        player.actionAtItemEnd = .pause
        var ns_st_id: String?
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                ns_st_id = labels.ns_st_id
            },
            end()
        ) {
            player.playbackSpeed = 2
            player.play()
        }
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                #expect(labels.ns_st_id != ns_st_id)
                #expect(labels.ns_st_rt == 200)
            }
        ) {
            player.replay()
        }
    }

    @Test
    func seekAfterPauseAtItemEnd() async {
        let player = Player(item: .simple(
            url: Stream.shortOnDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        player.actionAtItemEnd = .pause
        var ns_st_id: String?
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                ns_st_id = labels.ns_st_id
            },
            end()
        ) {
            player.play()
        }
        await expectAtLeastHits(
            play { labels in
                #expect(labels["media_title"] == "name")
                #expect(labels.ns_st_id != nil)
                #expect(labels.ns_st_id != ns_st_id)
            }
        ) {
            player.seek(to: .zero) { _ in
                player.play()
            }
        }
    }
}
