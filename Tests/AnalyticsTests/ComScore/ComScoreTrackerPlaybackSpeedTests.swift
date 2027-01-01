//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import PillarboxPlayer
import PillarboxStreams
import Testing

@MainActor
@Suite(.serialized, .analytics)
struct ComScoreTrackerPlaybackSpeedTests: ComScoreTestSuite {
    @Test
    func rateAtStart() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        player.playbackSpeed = 0.5

        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_rt == 50)
            }
        ) {
            player.play()
        }
    }
}
