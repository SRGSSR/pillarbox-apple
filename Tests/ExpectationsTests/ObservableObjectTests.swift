//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation
import PillarboxExpectations
import Testing

private class TestObservableObject: ObservableObject {
    @Published var publishedProperty1 = 1
    @Published var publishedProperty2 = "a"

    var nonPublishedProperty: Int {
        publishedProperty1 * 2
    }
}

@MainActor
struct ObservableObjectTests {
    @Test
    func nonPublishedPropertyInitialValue() async {
        let object = TestObservableObject()
        await expectAtLeastEqualPublished(
            values: [2],
            from: object.changePublisher(at: \.nonPublishedProperty)
        )
    }

    @Test
    func publishedPropertyInitialValue() async {
        let object = TestObservableObject()
        await expectAtLeastEqualPublished(
            values: [1],
            from: object.changePublisher(at: \.publishedProperty1)
        )
    }

    @Test
    func nonPublishedPropertyChanges() async {
        let object = TestObservableObject()
        await expectAtLeastEqualPublished(
            values: [2, 8, 8],
            from: object.changePublisher(at: \.nonPublishedProperty)
        ) {
            object.publishedProperty1 = 4
            object.publishedProperty2 = "b"
        }
    }

    @Test
    func publishedPropertyChanges() async {
        let object = TestObservableObject()
        await expectAtLeastEqualPublished(
            values: [1, 3, 3, 3],
            from: object.changePublisher(at: \.publishedProperty1)
        ) {
            object.publishedProperty1 = 2
            object.publishedProperty1 = 3
            object.publishedProperty2 = "b"
        }
    }

    @Test
    func deallocation() {
        var object: TestObservableObject? = .init()
        _ = object?.changePublisher(at: \.nonPublishedProperty)
        weak let weakObject = object
        autoreleasepool {
            object = nil
        }
        #expect(weakObject == nil)
    }
}
