//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import PillarboxExpectations
import Testing

@MainActor
final class ExpectAlwaysTests {
    private var value = 0

    @Test
    func success() async {
        await expectAlways(value == 0, during: .milliseconds(100))
    }

    @Test
    func failure() async {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.value = 1
        }
        await withKnownIssue {
            await expectAlways(value == 0, during: .milliseconds(500))
        }
    }
}
