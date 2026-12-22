//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import os

private struct SessionState {
    private(set) var id: String?
    private(set) var isStarted = false

    mutating func start() {
        id = UUID().uuidString.lowercased()
        isStarted = true
    }

    mutating func stop() {
        isStarted = false
    }

    mutating func reset() {
        id = nil
        isStarted = false
    }
}

final class TrackingSession: Sendable {
    private let session = OSAllocatedUnfairLock(initialState: SessionState())

    var id: String? {
        session.withLock(\.id)
    }

    var isStarted: Bool {
        session.withLock(\.isStarted)
    }

    func start() {
        session.withLock { session in
            session.start()
        }
    }

    func stop() {
        session.withLock { session in
            session.stop()
        }
    }

    func reset() {
        session.withLock { session in
            session.reset()
        }
    }
}
