//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Nimble
import os
import PillarboxStreams

// Each seek must complete exactly once, no matter how it ends, since `async` methods wait for its completion.
@MainActor
final class QueuePlayerSeekCompletionTests: TestCase {
    private let results = OSAllocatedUnfairLock<[Int: [Bool]]>(initialState: [:])

    nonisolated private func completion(index: Int) -> @Sendable (Bool) -> Void {
        { [results] finished in
            results.withLock { $0[index, default: []].append(finished) }
        }
    }

    private func readyPlayer() -> QueuePlayer {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = QueuePlayer(playerItem: item)
        expect(item.timeRange).toEventuallyNot(equal(.invalid))
        return player
    }

    func testSmoothSeekStartedFromCompletion() {
        let player = readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true) { [completion = completion(index: 2)] _ in
            player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion)
        }
        expect(self.results.withLock(\.self)).toEventually(equal([2: [true]]))
    }

    func testDeallocationDuringSeeks() {
        var player: QueuePlayer? = readyPlayer()
        autoreleasepool {
            player?.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
            player?.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
            player = nil
        }
        expect(self.results.withLock { $0.mapValues(\.count) }).toEventually(equal([1: 1, 2: 1]))
    }

    func testItemRemovalDuringSmoothSeeks() {
        let player = readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        player.removeAllItems()
        expect(self.results.withLock { $0.mapValues(\.count) }).toEventually(equal([1: 1, 2: 1]))
    }

    func testItemRemovalDuringSeek() {
        let player = readyPlayer()
        player.seek(to: CMTime(value: 1, timescale: 1), completionHandler: completion(index: 1))
        player.removeAllItems()
        expect(self.results.withLock { $0.mapValues(\.count) }).toEventually(equal([1: 1]))
    }

    func testItemReplacementDuringSmoothSeeks() {
        let player = readyPlayer()
        player.insert(AVPlayerItem(url: Stream.shortOnDemand.url), after: nil)
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        player.advanceToNextItem()
        expect(self.results.withLock { $0.mapValues(\.count) }).toEventually(equal([1: 1, 2: 1]))
    }

    func testSmoothSeeksWithFailedItem() {
        let item = AVPlayerItem(url: Stream.unavailable.url)
        let player = QueuePlayer(playerItem: item)
        expect(item.status).toEventually(equal(.failed))
        player.seek(to: CMTime(value: 1, timescale: 1), smooth: true, completionHandler: completion(index: 1))
        player.seek(to: CMTime(value: 2, timescale: 1), smooth: true, completionHandler: completion(index: 2))
        expect(self.results.withLock { $0.mapValues(\.count) }).toEventually(equal([1: 1, 2: 1]))
    }

    func testManySeeks() {
        let player = readyPlayer()
        for index in 0..<50 {
            player.seek(
                to: CMTime(value: CMTimeValue(index % 10), timescale: 1),
                smooth: index.isMultiple(of: 3),
                completionHandler: completion(index: index)
            )
            RunLoop.current.run(until: Date(timeIntervalSinceNow: 0.002 * Double(index % 5)))
        }
        expect(self.results.withLock(\.count)).toEventually(equal(50))
        expect(self.results.withLock { $0.values.allSatisfy { $0.count == 1 } }).toAlways(beTrue(), until: .seconds(1))
    }
}
