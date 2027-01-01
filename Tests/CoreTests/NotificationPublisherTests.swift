//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Foundation
import PillarboxExpectations
import Testing

struct NotificationPublisherTests {
    @Test
    func withObject() async throws {
        let object = TestObject()
        let notificationCenter = NotificationCenter.default
        try await waitForSingleOutput(from: notificationCenter.weakPublisher(for: .testNotification, object: object).first()) {
            notificationCenter.post(name: .testNotification, object: object)
        }
    }

    @Test
    func withNSObject() async throws {
        let object = TestNSObject()
        let notificationCenter = NotificationCenter.default
        try await waitForSingleOutput(from: notificationCenter.weakPublisher(for: .testNotification, object: object).first()) {
            notificationCenter.post(name: .testNotification, object: object)
        }
    }

    @Test
    func afterObjectRelease() async {
        let notificationCenter = NotificationCenter.default
        var object: TestObject? = TestObject()
        let publisher = notificationCenter.weakPublisher(for: .testNotification, object: object).first()

        weak let weakObject = object
        autoreleasepool {
            object = nil
        }
        #expect(weakObject == nil)

        // We were interested in notifications from `object` only. After its release we should not receive other
        // notifications from any other source anymore.
        await expectNothingPublished(from: publisher, during: .seconds(1)) {
            notificationCenter.post(name: .testNotification, object: nil)
        }
    }
}
