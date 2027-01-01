//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import PillarboxExpectations
import Testing

struct ExpectCloseTests {
    @Test
    func success() {
        expectClose(1.1, to: 1, within: 0.2)
    }

    @Test
    func failureWithDistantValue() {
        withKnownIssue {
            expectClose(1.3, to: 1, within: 0.2)
        }
    }

    @Test
    func failureWithNilValue() {
        withKnownIssue {
            expectClose(nil, to: 1, within: 0.2)
        }
    }
}
