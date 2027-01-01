//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import Foundation
import PillarboxExpectations
import Testing

struct WeakCapturePublisherTests {
    @Test
    func deallocation() async {
        var object: TestObject? = .init()
        let publisher = Just("output")
            .weakCapture(object)

        weak let weakObject = object
        autoreleasepool {
            object = nil
        }
        #expect(weakObject == nil)

        await expectNothingPublished(from: publisher, during: .seconds(1))
    }

    @Test
    func delivery() async {
        let object = TestObject(identifier: "weak_capture")
        let publisher = Just("output")
            .weakCapture(object, at: \.identifier)
        await expectAtLeastPublished(
            values: [("output", "weak_capture")],
            from: publisher
        ) { output1, output2 in
            output1.0 == output2.0 && output1.1 == output2.1
        }
    }
}
