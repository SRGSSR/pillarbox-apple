//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import PillarboxExpectations
import Testing

struct WaitUntilTests {
    @Test
    func success() async {
        await waitUntil { done in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                done()
            }
        }
    }

    @Test
    func failure() async {
        await withKnownIssue {
            await waitUntil(timeout: .milliseconds(100)) { _ in }
        }
    }
}
