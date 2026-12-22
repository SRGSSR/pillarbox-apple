//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import os
import PillarboxExpectations
import PillarboxStreams
import Testing

// Each seek must complete exactly once, no matter how it ends, since `async` methods wait for its completion.
@MainActor
struct QueuePlayerSeekCompletionTests {
    private let results = OSAllocatedUnfairLock<[Int: [Bool]]>(initialState: [:])

    nonisolated private func completion(index: Int) -> @Sendable (Bool) -> Void {
        { [results] finished in
            results.withLock { $0[index, default: []].append(finished) }
        }
    }

    private func readyPlayer() async -> QueuePlayer {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.timeRange != .invalid)
        return player
    }

    @Test
    func smoothSeekStartedFromCompletion() async {
        let player = await readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true) { [completion = completion(index: 2)] _ in
            player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion)
        }
        await expectEventually(self.results.withLock(\.self), equals: [2: [true]])
    }

    @Test
    func deallocationDuringSeeks() async {
        var player: QueuePlayer? = await readyPlayer()
        autoreleasepool {
            player?.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
            player?.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
            player = nil
        }
        await expectEventually(self.results.withLock { $0.mapValues(\.count) }, equals: [1: 1, 2: 1])
    }

    @Test
    func itemRemovalDuringSmoothSeeks() async {
        let player = await readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        player.removeAllItems()
        await expectEventually(self.results.withLock { $0.mapValues(\.count) }, equals: [1: 1, 2: 1])
    }

    @Test
    func itemRemovalDuringSeek() async {
        let player = await readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), completionHandler: completion(index: 1))
        player.removeAllItems()
        await expectEventually(self.results.withLock { $0.mapValues(\.count) }, equals: [1: 1])
    }

    @Test
    func itemReplacementDuringSmoothSeeks() async {
        let player = await readyPlayer()
        player.insert(AVPlayerItem(url: Stream.shortOnDemand.url), after: nil)
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        player.advanceToNextItem()
        await expectEventually(self.results.withLock { $0.mapValues(\.count) }, equals: [1: 1, 2: 1])
    }

    @Test
    func smoothSeeksWithFailedItem() async {
        let item = AVPlayerItem(url: Stream.unavailable.url)
        let player = QueuePlayer(playerItem: item)
        await expectEventually(item.status, equals: .failed)
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        await expectEventually(self.results.withLock { $0.mapValues(\.count) }, equals: [1: 1, 2: 1])
    }

    @Test
    func manySeeks() async {
        let player = await readyPlayer()
        for index in 0..<50 {
            player.seek(
                to: CMTime(value: CMTimeValue(index % 10), timescale: 1),
                smooth: index.isMultiple(of: 3),
                completionHandler: completion(index: index)
            )
            try? await Task.sleep(for: .milliseconds(2 * (index % 5)))
        }
        await expectEventually(self.results.withLock(\.count), equals: 50)
        await expectAlways(self.results.withLock { $0.values.allSatisfy { $0.count == 1 } }, during: .seconds(1))
    }
}
