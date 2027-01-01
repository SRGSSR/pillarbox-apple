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
struct CommandersActTrackerPositionTests: CommandersActTestSuite {
    @Test
    func livePlayback() async throws {
        let player = Player(item: .simple(
            url: Stream.live.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        await expectEventually(player.playbackState, equals: .playing)
        try await Task.sleep(for: .seconds(2))

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_position == 2)
            }
        ) {
            player.pause()
        }
    }

    @Test
    func dvrPlayback() async throws {
        let player = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player.play()
        await expectEventually(player.playbackState, equals: .playing)
        try await Task.sleep(for: .seconds(2))

        await expectAtLeastHits(
            pause { labels in
                #expect(labels.media_position == 2)
            }
        ) {
            player.pause()
        }
    }

    @Test
    func seekDuringDvrPlayback() async {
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
                #expect(labels.media_position == 0)
            },
            play { labels in
                #expect(labels.media_position == 0)
            }
        ) {
            player.seek(at(.init(value: 7, timescale: 1)))
        }
    }

    @Test
    func destroyDuringLivePlayback() async throws {
        var player: Player? = Player(item: .simple(
            url: Stream.live.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        await expectEventually(player?.playbackState, equals: .playing)
        try await Task.sleep(for: .seconds(2))

        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_position == 2)
            }
        ) {
            player = nil
        }
    }

    @Test
    func destroyDuringDvrPlayback() async throws {
        var player: Player? = Player(item: .simple(
            url: Stream.dvr.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        ))

        player?.play()
        await expectEventually(player?.playbackState, equals: .playing)
        try await Task.sleep(for: .seconds(2))

        await expectAtLeastHits(
            stop { labels in
                #expect(labels.media_position == 2)
            }
        ) {
            player = nil
        }
    }

    @Test
    func onDemandStartAtGivenPosition() async {
        let item = PlayerItem.simple(
            url: Stream.onDemand.url,
            trackerAdapters: [
                CommandersActTracker.adapter(configuration: nil) { _ in .test }
            ]
        )
        let player = Player(item: item)
        await expectAtLeastHits(
            play { labels in
                #expect(labels.media_position == 100)
            }
        ) {
            player.resume(at(.init(value: 100, timescale: 1)), in: item)
            player.play()
        }
    }
}
