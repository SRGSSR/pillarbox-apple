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
struct ComScoreTrackerSeekTests: ComScoreTestSuite {
    @Test
    func seekWhilePlaying() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }

        let position = player.time().seconds
        await expectAtLeastHits(
            pause { labels in
                expectClose(labels.ns_st_po, to: position, within: 0.5)
            },
            play { labels in
                expectClose(labels.ns_st_po, to: 7, within: 0.5)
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectEventually(player.playbackState, equals: .paused)

        await expectNoHits(during: .milliseconds(500)) {
            player.seek(at(.init(value: 7, timescale: 1)))
        }

        await expectAtLeastHits(
            play { labels in
                expectClose(labels.ns_st_po, to: 7, within: 0.5)
            }
        ) {
            player.play()
        }
    }
}
