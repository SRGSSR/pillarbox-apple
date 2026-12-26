//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import PillarboxExpectations
import Testing

@MainActor
struct ExpectEventuallyTests {
    @Test
    func successWithEqualValue() async {
        var value = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            value = 1
        }
        await expectEventually(value, equals: 1)
    }

    @Test
    func successWithSatisfiedCondition() async {
        var value = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            value = 1
        }
        await expectEventually(value > 0)
    }

    @Test
    func failureWithDifferentValue() async {
        await withKnownIssue {
            await expectEventually(0, equals: 1, timeout: .milliseconds(100))
        }
    }

    @Test
    func failureWithUnsatisfiedCondition() async {
        await withKnownIssue {
            await expectEventually(false, timeout: .milliseconds(100))
        }
    }
}
