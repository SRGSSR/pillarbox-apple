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
struct ComScoreTrackerRateTests: ComScoreTestSuite {
    @Test
    func initialRate() async {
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
    func whenDifferentRateApplied() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            playrt { labels in
                #expect(labels.ns_st_rt == 200)
            }
        ) {
            player.playbackSpeed = 2
        }
    }

    @Test
    func whenSameRateApplied() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectNoHits(during: .seconds(1)) {
            player.playbackSpeed = 1
        }
    }
}
