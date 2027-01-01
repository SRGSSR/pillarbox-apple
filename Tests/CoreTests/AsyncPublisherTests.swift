//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import PillarboxExpectations
import Testing

private struct MockError: Error {}

struct AsyncPublisherTests {
    @Test
    func nonThrowingSuccess() async {
        let publisher = AsyncPublisher {
            "success"
        }
        await expectOnlyEqualPublished(values: ["success"], from: publisher)
    }

    @Test
    func throwingSuccess() async throws {
        let publisher = AsyncPublisher {
            try await Task.sleep(for: .milliseconds(500))
        }
        await expectSuccess(from: publisher)
    }

    @Test
    func throwingFailure() async {
        let publisher = AsyncPublisher {
            throw MockError()
        }
        await expectFailure(from: publisher)
    }
}
