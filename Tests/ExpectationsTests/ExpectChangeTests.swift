//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import PillarboxExpectations
import Testing

private class TestObservableObject: ObservableObject {
    @Published var value = 0
}

@MainActor
struct ExpectChangeTests {
    @Test
    func change() async {
        let object = TestObservableObject()
        await expectChange(from: object) {
            object.value = 1
        }
    }

    @Test
    func noChange() async {
        let object = TestObservableObject()
        await withKnownIssue {
            await expectChange(from: object, timeout: .milliseconds(100))
        }
    }
}
