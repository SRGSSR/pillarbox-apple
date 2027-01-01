//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import PillarboxExpectations
import Testing

@MainActor
struct ExpectAlwaysTests {
    @Test
    func success() async {
        await expectAlways(true, during: .milliseconds(100))
    }

    @Test
    func failure() async {
        var value = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            value = 1
        }
        await withKnownIssue {
            await expectAlways(value == 0, during: .milliseconds(500))
        }
    }
}
