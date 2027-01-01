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
struct CommandersActTrackerSeekTests: CommandersActTestSuite {
    @Test
    func seekWhilePlaying() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            seek { labels in
                #expect(labels.media_position == 0)
            },
            play { labels in
                #expect(labels.media_position == 7)
            }
        ) {
            player.seek(at(.init(value: 7, timescale: 1)))
        }
    }

    @Test
    func seekWhilePaused() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectEventually(player.playbackState, equals: .paused)

        await expectNoHits(during: .milliseconds(500)) {
            player.seek(at(.init(value: 7, timescale: 1)))
        }

        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_position == 7)
            }
        ) {
            player.play()
        }
    }

    @Test
    func destroyPlayerWhileSeeking() async {
        var player: Player? = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player?.play()
        }

        await expectAtLeastHits(
            seek { labels in
                #expect(labels.media_position == 0)
            },
            stop { labels in
                #expect(labels.media_position == 7)
            }
        ) {
            player?.seek(at(.init(value: 7, timescale: 1)))
            player = nil
        }
    }
}
