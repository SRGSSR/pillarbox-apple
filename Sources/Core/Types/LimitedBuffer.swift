//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os

private final class UnprotectedLimitedBuffer<T> {
    private let size: Int

    private(set) var values = [T]()

    init(size: Int) {
        assert(size >= 0)
        self.size = size
    }

    func append(_ t: T) {
        guard size > 0 else { return }
        values.append(t)
        if values.count > size {
            values.removeFirst(values.count - size)
        }
    }
}

/// A thread-safe buffer able to hold a maximum number of values.
final class LimitedBuffer<T> {
    private let buffer: OSAllocatedUnfairLock<UnprotectedLimitedBuffer<T>>

    var values: [T] {
        buffer.withLockUnchecked(\.values)
    }

    init(size: Int) {
        buffer = .init(uncheckedState: .init(size: size))
    }

    func append(_ t: T) {
        buffer.withLockUnchecked { buffer in
            buffer.append(t)
        }
    }
}

extension LimitedBuffer: Sendable where T: Sendable {}
