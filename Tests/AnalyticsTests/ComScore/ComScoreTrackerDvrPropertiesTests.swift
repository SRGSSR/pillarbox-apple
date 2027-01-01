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
struct ComScoreTrackerDvrPropertiesTests: ComScoreTestSuite {
    @Test
    func onDemand() async {
        let player = Player(item: .simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_ldw == 0)
                #expect(labels.ns_st_ldo == 0)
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_ldw == 0)
                #expect(labels.ns_st_ldo == 0)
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectAtLeastHits(
            play { labels in
                #expect(labels.ns_st_ldo == 0)
                #expect(labels.ns_st_ldw == Stream.dvr.duration.seconds)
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
                ComScoreTracker.adapter { _ in .test }
            ]
        ))

        await expectAtLeastHits(play()) {
            player.play()
        }

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.ns_st_ldo == 0)
                #expect(labels.ns_st_ldw == Stream.dvr.duration.seconds)
            },
            play { labels in
                expectClose(labels.ns_st_ldo, to: 10, within: 3)
                #expect(labels.ns_st_ldw == Stream.dvr.duration.seconds)
            }
        ) {
            player.seek(at(player.time() - CMTime(value: 10, timescale: 1)))
        }
    }
}
