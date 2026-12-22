//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxMonitoring

import Testing

struct TrackingSessionTests {
    @Test
    func empty() {
        let session = TrackingSession()
        #expect(session.id == nil)
        #expect(!session.isStarted)
    }

    @Test
    func start() {
        let session = TrackingSession()
        session.start()
        #expect(session.id != nil)
        #expect(session.isStarted)
    }

    @Test
    func stop() {
        let session = TrackingSession()
        session.start()
        session.stop()
        #expect(session.id != nil)
        #expect(!session.isStarted)
    }

    @Test
    func reset() {
        let session = TrackingSession()
        session.start()
        session.reset()
        #expect(session.id == nil)
        #expect(!session.isStarted)
    }
}
