//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import PillarboxExpectations
import Testing

@Suite(.requiresCrashSupport)
struct ExpectCrashTests {
    @Test
    func crash() {
        expectCrash {
            preconditionFailure("Expected")
        }
    }

    @Test
    func noCrash() {
        withKnownIssue {
            expectCrash {}
        }
    }
}
