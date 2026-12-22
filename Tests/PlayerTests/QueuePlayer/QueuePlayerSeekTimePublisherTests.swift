//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct QueuePlayerSeekTimePublisherTests {
    @Test
    func empty() async {
        let player = QueuePlayer()
        await expectAtLeastEqualPublished(
            values: [nil],
            from: player.seekTimePublisher()
        )
    }

    @Test
    func seek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        let time = CMTime(value: 1, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time)
        }
    }

    @Test
    func multipleSeek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time1, nil, time2, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time1)
            player.seek(to: time2)
        }
    }

    @Test
    func multipleSeeksAtTheSameLocation() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        let time = CMTime(value: 1, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time, nil, time, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time)
            player.seek(to: time)
        }
    }

    @Test
    func multipleSeeksWithinTimeRange() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        player.play()
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time1, time2, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time1)
            player.seek(to: time2)
        }
    }

    @Test
    func unfinishedSeek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time = CMTime(value: 10, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time)
            item.cancelPendingSeeks()
        }
    }

    @Test
    func multipleSeeksAtTheSameLocationWithinTimeRange() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        player.play()
        await expectEventually(item.timeRange != .invalid)

        let time = CMTime(value: 1, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [nil, time, nil],
            from: player.seekTimePublisher()
        ) {
            player.seek(to: time)
            player.seek(to: time)
        }
    }
}
