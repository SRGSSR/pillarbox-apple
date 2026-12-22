//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import DequeModule

/// Tracks pending seeks so that each of them completes exactly once.
struct SeekQueue: Sendable {
    enum Action: Equatable {
        /// Nothing to do, another seek is still being performed.
        case wait

        /// The seek must be performed.
        case perform(Seek)

        /// The seek ended successfully.
        case complete(Seek)
    }

    /// Seeks superseded by a more recent one.
    struct Superseded {
        let seeks: [Seek]

        /// Seeks superseded by a smooth seek are considered to be finished.
        let finished: Bool

        func complete() {
            seeks.forEach { $0.completionHandler(finished) }
        }
    }

    private var pendingSeeks: Deque<Seek> = []
    private var runningCount = 0

    /// The most recent seek, which supersedes all other ones.
    var target: Seek? {
        pendingSeeks.last
    }

    /// Adds a seek.
    ///
    /// - Returns: `true` if the seek must be performed immediately.
    mutating func append(_ seek: Seek) -> Bool {
        pendingSeeks.append(seek)
        return !seek.isSmooth || pendingSeeks.count == 1
    }

    /// Must be called when a seek starts being performed.
    mutating func start() {
        runningCount += 1
    }

    /// Must be called when a seek ends being performed.
    ///
    /// - Returns: The seeks which have been superseded by the target seek, and the action to perform next.
    mutating func end(_ seek: Seek, finished: Bool) -> (superseded: Superseded, action: Action) {
        runningCount -= 1
        guard let target = pendingSeeks.popLast() else { return (.init(seeks: [], finished: false), .wait) }
        let superseded = Superseded(seeks: Array(pendingSeeks), finished: target.isSmooth)
        if finished, seek == target {
            pendingSeeks = []
            return (superseded, .complete(target))
        }
        else {
            pendingSeeks = [target]
            return (superseded, runningCount == 0 ? .perform(target) : .wait)
        }
    }

    /// Removes and returns all pending seeks.
    mutating func removeAll() -> [Seek] {
        defer {
            pendingSeeks = []
        }
        return Array(pendingSeeks)
    }
}
