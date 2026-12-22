//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Foundation
import Testing

struct NotificationPublisherDeallocationTests {
    @Test
    func releaseWithObject() {
        let notificationCenter = NotificationCenter.default
        var object: TestObject? = TestObject()
        let publisher = notificationCenter.weakPublisher(for: .testNotification, object: object).first()

        weak let weakObject = object
        var isReceived = false
        autoreleasepool {
            let cancellable = publisher.sink { _ in
                isReceived = true
            }
            notificationCenter.post(name: .testNotification, object: object)
            cancellable.cancel()
            object = nil
        }
        #expect(isReceived)
        #expect(weakObject == nil)
    }

    @Test
    func releaseWithNSObject() {
        let notificationCenter = NotificationCenter.default
        var object: TestNSObject? = TestNSObject()
        let publisher = notificationCenter.weakPublisher(for: .testNotification, object: object).first()

        weak let weakObject = object
        var isReceived = false
        autoreleasepool {
            let cancellable = publisher.sink { _ in
                isReceived = true
            }
            notificationCenter.post(name: .testNotification, object: object)
            cancellable.cancel()
            object = nil
        }
        #expect(isReceived)
        #expect(weakObject == nil)
    }
}
