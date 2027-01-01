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

private class QueuePlayerMock: QueuePlayer, @unchecked Sendable {
    private let _seeks = OSAllocatedUnfairLock(initialState: 0)

    nonisolated var seeks: Int {
        _seeks.withLock(\.self)
    }

    override nonisolated func enqueue(seek: Seek, completion: @escaping @Sendable () -> Void) {
        _seeks.withLock { $0 += 1 }
        super.enqueue(seek: seek, completion: completion)
    }
}

@MainActor
struct QueuePlayerSeekTests {
    // swiftlint:disable:previous type_body_length

    @Test(.requiresCrashSupport)
    func notificationsForSeekWithInvalidTime() {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        expectCrash { player.seek(to: .invalid) }
    }

    @Test
    func notificationsForSeekWithEmptyPlayer() async {
        let player = QueuePlayer()
        await expectNothingPublished(from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek), during: .zero) {
            player.seek(to: CMTime(value: 1, timescale: 1)) { finished in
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
            player.seek(to: time) { finished in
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
            player.seek(to: time1) { finished in
                #expect(finished)
            }
            player.seek(to: time2) { finished in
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
            player.seek(to: time1) { finished in
                #expect(!finished)
            }
            player.seek(to: time2) { finished in
                #expect(finished)
            }
        }
    }

    @Test
    func notificationsForSeekAfterSmoothSeekWithinTimeRange() async {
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
                #expect(!finished)
            }
            player.seek(to: time2) { finished in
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

        player.seek(to: time1, completionHandler: completion(index: 1))
        player.seek(to: time2, completionHandler: completion(index: 2))
        player.seek(to: time3, completionHandler: completion(index: 3))

        await expectEventually(results.withLock(\.self), equals: [
            1: false,
            2: false,
            3: true,
        ])
    }

    @Test
    func completionsForMultipleSmoothSeeksEndingWithSeek() async {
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
        player.seek(to: time3, smooth: false, completionHandler: completion(index: 3))

        await expectEventually(results.withLock(\.self), equals: [
            1: false,
            2: false,
            3: true,
        ])
    }

    // Checks that time is not jumping back when seeking forward several times in a row (no tolerance before is allowed
    // in this test as otherwise the player is allowed to pick a position before the desired position),
    @Test
    func multipleSeekMonotonicity() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        player.play()
        await expectEventually(item.timeRange != .invalid)

        let values = await collectOutput(
            from: player.smoothCurrentTimePublisher(interval: CMTime(value: 1, timescale: 10), queue: .main),
            during: .seconds(3)
        ) {
            player.seek(to: CMTime(value: 8, timescale: 1), toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                player.seek(to: CMTime(value: 10, timescale: 1), toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                    player.seek(to: CMTime(value: 12, timescale: 1), toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                        player.seek(to: CMTime(value: 100, timescale: 1), toleranceBefore: .zero, toleranceAfter: .zero) { _ in
                            player.seek(to: CMTime(value: 100, timescale: 1), toleranceBefore: .zero, toleranceAfter: .zero)
                        }
                    }
                }
            }
        }
        #expect(values.sorted() == values)
    }

    @Test
    func notificationCompletionOrder() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time = CMTime(value: 1, timescale: 1)
        let notificationName = Notification.Name("SeekCompleted")
        await expectAtLeastEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time]),
                Notification(name: .didSeek, object: player),
                Notification(name: notificationName, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek, notificationName)
        ) {
            player.seek(to: time) { _ in
                QueuePlayer.notificationCenter.post(name: notificationName, object: player)
            }
        }
    }

    @Test
    func notificationCompletionOrderWithMultipleSeeks() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        let time2 = CMTime(value: 2, timescale: 1)
        let notificationName1 = Notification.Name("SeekCompleted1")
        let notificationName2 = Notification.Name("SeekCompleted2")
        await expectAtLeastEqualPublished(
            values: [
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time1]),
                Notification(name: .willSeek, object: player, userInfo: [SeekNotificationKey.time: time2]),
                Notification(name: notificationName1, object: player),
                Notification(name: .didSeek, object: player),
                Notification(name: notificationName2, object: player),
            ],
            from: QueuePlayer.notificationCenter.publisher(for: .willSeek, .didSeek, notificationName1, notificationName2)
        ) {
            player.seek(to: time1) { _ in
                QueuePlayer.notificationCenter.post(name: notificationName1, object: player)
            }
            player.seek(to: time2) { _ in
                QueuePlayer.notificationCenter.post(name: notificationName2, object: player)
            }
        }
    }

    @Test
    func enqueue() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayerMock(playerItem: item)
        await expectEventually(player.timeRange != .invalid)
        await waitUntil { done in
            player.seek(to: CMTime(value: 1, timescale: 1))
            player.seek(to: CMTime(value: 2, timescale: 1))
            player.seek(to: CMTime(value: 3, timescale: 1))
            player.seek(to: CMTime(value: 4, timescale: 1))
            player.seek(to: CMTime(value: 5, timescale: 1)) { _ in
                done()
            }
        }
        #expect(player.seeks == 5)
    }

    @Test
    func enqueueSmooth() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayerMock(playerItem: item)
        await expectEventually(player.timeRange != .invalid)
        await waitUntil { done in
            player.seek(to: CMTime(value: 1, timescale: 1), smooth: true) { _ in }
            player.seek(to: CMTime(value: 2, timescale: 1), smooth: true) { _ in }
            player.seek(to: CMTime(value: 3, timescale: 1), smooth: true) { _ in }
            player.seek(to: CMTime(value: 4, timescale: 1), smooth: true) { _ in }
            player.seek(to: CMTime(value: 5, timescale: 1), smooth: true) { _ in
                done()
            }
        }
        #expect(player.seeks == 2)
    }

    @Test
    func targetSeekTimeWithMultipleSeeks() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(player.timeRange != .invalid)

        let time1 = CMTime(value: 1, timescale: 1)
        player.seek(to: time1) { _ in }
        #expect(player.targetSeekTime == time1)

        let time2 = CMTime(value: 2, timescale: 1)
        player.seek(to: time2) { _ in }
        #expect(player.targetSeekTime == time2)
    }
}
