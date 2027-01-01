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

@MainActor
@Suite(.serialized, .analytics)
struct CommandersActTrackerDvrPropertiesTests: CommandersActTestSuite {
    @Test
    func onDemand() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_timeshift == nil)
            }
        ) {
            player.play()
        }
    }

    @Test
    func live() async {
        let player = Player(item: .simple(
            url: Stream.live.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_timeshift == 0)
            }
        ) {
            player.play()
        }
    }

    @Test
    func dvrAtLiveEdge() async {
        let player = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_timeshift == 0)
            }
        ) {
            player.play()
        }
    }

    @Test
    func dvrAwayFromLiveEdge() async {
        let player = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            seek { labels in
                #expect(labels.media_timeshift == 0)
            },
            play { labels in
                expectClose(labels.media_timeshift, to: 4, within: 2)
            }
        ) {
            player.seek(at(player.time() - CMTime(value: 4, timescale: 1)))
        }
    }

    @Test
    func destroyPlayerDuringPlayback() async {
        var player: Player? = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectAtLeastHits(play()) {
            player?.play()
        }
        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_position != nil)
            }
        ) {
            player = nil
        }
    }

    @Test
    func destroyPlayerWhileInitiallyPaused() async {
        var player: Player? = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))
        await expectEventually(player?.playbackState, equals: .paused)

        await expectNoHits(during: .milliseconds(500)) {
            player = nil
        }
    }
}
