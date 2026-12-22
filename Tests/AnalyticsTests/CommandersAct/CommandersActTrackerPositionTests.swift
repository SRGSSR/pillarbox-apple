//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxAnalytics

import CoreMedia
import Nimble
import PillarboxCircumspect
import PillarboxPlayer
import PillarboxStreams

@MainActor
final class CommandersActTrackerPositionTests: CommandersActTestCase {
    func testLivePlayback() {
        let player = Player(item: .simple(
            url: Stream.live.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        expect(player.playbackState).toEventually(equal(.playing))
        wait(for: .seconds(2))

        expectAtLeastHits(
            pause { labels in
                expect(labels.media_position).to(equal(2))
            }
        ) {
            player.pause()
        }
    }

    func testDvrPlayback() {
        let player = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        expect(player.playbackState).toEventually(equal(.playing))
        wait(for: .seconds(2))

        expectAtLeastHits(
            pause { labels in
                expect(labels.media_position).to(equal(2))
            }
        ) {
            player.pause()
        }
    }

    func testSeekDuringDvrPlayback() {
        let player = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        expect(player.playbackState).toEventually(equal(.playing))

        expectAtLeastHits(
            seek { labels in
                expect(labels.media_position).to(equal(0))
            },
            play { labels in
                expect(labels.media_position).to(equal(0))
            }
        ) {
            player.seek(at(.init(value: 7, timescale: 1)))
        }
    }

    func testDestroyDuringLivePlayback() {
        var player: Player? = Player(item: .simple(
            url: Stream.live.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        expect(player?.playbackState).toEventually(equal(.playing))
        wait(for: .seconds(2))

        expectAtLeastHits(
            stop { labels in
                expect(labels.media_position).to(equal(2))
            }
        ) {
            player = nil
        }
    }

    func testDestroyDuringDvrPlayback() {
        var player: Player? = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        expect(player?.playbackState).toEventually(equal(.playing))
        wait(for: .seconds(2))

        expectAtLeastHits(
            stop { labels in
                expect(labels.media_position).to(equal(2))
            }
        ) {
            player = nil
        }
    }

    func testOnDemandStartAtGivenPosition() {
        let item = PlayerItem.simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        )
        let player = Player(item: item)
        expectAtLeastHits(
            play { labels in
                expect(labels.media_position).to(equal(100))
            }
        ) {
            player.resume(at(.init(value: 100, timescale: 1)), in: item)
            player.play()
        }
    }
}
