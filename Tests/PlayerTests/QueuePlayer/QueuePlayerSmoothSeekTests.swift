//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import OrderedCollections
import os
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct QueuePlayerSmoothSeekTests {
    @Test
    func notificationsForSeekWithEmptyPlayer() async {
        let player = QueuePlayer()
        await expectNothingPublished(from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek), during: .zero) {
            player.seek(to: CMTime(value: 1, timescale: 1), smooth: true) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func notificationsForSeek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        let time = CMTime(value: 1, timescale: 1)
        await expectEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time]),
                Notification(name: .didSeek, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek),
            during: .zero
        ) {
            player.seek(to: time, smooth: true) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func notificationsForMultipleSeeks() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        await expectEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time1]),
                Notification(name: .didSeek, object: player),

                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time2]),
                Notification(name: .didSeek, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek),
            during: .zero
        ) {
            player.seek(to: time1, smooth: true) { finished in
                #expect(finished)
            }
            player.seek(to: time2, smooth: true) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func notificationsForMultipleSeeksWithinTimeRange() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time1]),
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time2]),
                Notification(name: .didSeek, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek)
        ) {
            player.seek(to: time1, smooth: true) { finished in
                #expect(finished)
            }
            player.seek(to: time2, smooth: true) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func notificationsForSmoothSeekAfterSeekWithinTimeRange() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        await expectAtLeastEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time1]),
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time2]),
                Notification(name: .didSeek, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek)
        ) {
            player.seek(to: time1) { finished in
                #expect(finished)
            }
            player.seek(to: time2, smooth: true) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func completionsForMultipleSeeks() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        let time3 = CMTime(value: 3, timescale: 1)

        let results = OSAllocatedUnfairLock(initialState: OrderedDictionary<Int, Bool>())

        func completion(index: Int) -> (@Sendable (Bool) -> Void) {
            { finished in
                let previousResult = results.withLock { $0.updateValue(finished, forKey: index) }
                #expect(previousResult == nil)
            }
        }

        player.seek(to: time1, smooth: true, completionHandler: completion(index: 1))
        player.seek(to: time2, smooth: true, completionHandler: completion(index: 2))
        player.seek(to: time3, smooth: true, completionHandler: completion(index: 3))

        await expectEventually(results.withLock(\.self), equals: [
            1: true,
            2: true,
            3: true,
        ])
    }

    @Test
    func completionsForMultipleSeeksEndingWithSmoothSeek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        let time3 = CMTime(value: 3, timescale: 1)

        let results = OSAllocatedUnfairLock(initialState: OrderedDictionary<Int, Bool>())

        func completion(index: Int) -> (@Sendable (Bool) -> Void) {
            { finished in
                let previousResult = results.withLock { $0.updateValue(finished, forKey: index) }
                #expect(previousResult == nil)
            }
        }

        player.seek(to: time1, smooth: false, completionHandler: completion(index: 1))
        player.seek(to: time2, smooth: false, completionHandler: completion(index: 2))
        player.seek(to: time3, smooth: true, completionHandler: completion(index: 3))

        await expectEventually(results.withLock(\.self), equals: [
            1: false,
            2: true,
            3: true,
        ])
    }

    @Test
    func targetSeekTimeWithMultipleSeeks() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(player.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        player.seek(to: time1, smooth: true) { _ in }
        #expect(player.targetSeekTime == time1)

        let time2 = CMTime(value: 2, timescale: 1)
        player.seek(to: time2, smooth: true) { _ in }
        #expect(player.targetSeekTime == time2)
    }

    @Test
    func smoothSeekAfterUnfinishedSeek() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        player.seek(to: CMTime(value: 10, timescale: 1)) { _ in }
        item.cancelPendingSeeks()

        await waitUntil { done in
            player.seek(to: CMTime(value: 20, timescale: 1), smooth: true) { finished in
                #expect(finished)
                done()
            }
        }
    }
}
