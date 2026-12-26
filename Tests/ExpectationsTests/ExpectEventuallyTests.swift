//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import PillarboxExpectations
import Testing

@MainActor
final class ExpectEventuallyTests {
    private var value = 0

    @Test
    func success() async {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.value = 1
        }
        await expectEventually(value, equals: 1)
        await expectEventually(value > 0)
    }

    @Test
    func failureWithDifferentValue() async {
        await withKnownIssue {
            await expectEventually(value, equals: 1, timeout: .milliseconds(100))
        }
    }

    @Test
    func failureWithUnsatisfiedCondition() async {
        await withKnownIssue {
            await expectEventually(value > 0, timeout: .milliseconds(100))
        }
    }
}
