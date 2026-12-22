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

    // Blocks created on the main actor must not be executed on another thread, otherwise the associated isolation check
    // would be mistaken for an expected crash.
    @MainActor
    @Test
    func noCrashOnMainActor() {
        withKnownIssue {
            expectCrash {
                MainActor.assertIsolated()
            }
        }
    }
}
