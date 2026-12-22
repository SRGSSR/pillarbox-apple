//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import os
import Testing

/// Waits until some action calls the provided closure to signal that it is done.
public func waitUntil(
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    action: (@escaping @Sendable () -> Void) -> Void
) async {
    let isDone = OSAllocatedUnfairLock(initialState: false)
    action {
        isDone.withLock { $0 = true }
    }
    guard await !poll(timeout: timeout, until: { isDone.withLock(\.self) }) else { return }
    Issue.record("Expected action still not done after \(timeout)", sourceLocation: sourceLocation)
}
