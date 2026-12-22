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
final class ComScoreTrackerPlaybackSpeedTests: ComScoreTestCase {
    func testRateAtStart() {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))
        player.playbackSpeed = 0.5

        expectAtLeastHits(
            play { labels in
                expect(labels.ns_st_rt).to(equal(50))
            }
        ) {
            player.play()
        }
    }
}
