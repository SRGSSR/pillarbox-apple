//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation
import PillarboxExpectations
import Testing

struct WaitForSingleOutputTests {
    @Test
    func success() async throws {
        let output = try await waitForSingleOutput(from: Just(1).delay(for: .milliseconds(10), scheduler: DispatchQueue.main))
        #expect(output == 1)
    }

    @Test
    func failureWithSeveralOutputs() async {
        await withKnownIssue {
            try await waitForSingleOutput(from: [1, 2].publisher)
        }
    }

    @Test
    func failureWithFailingPublisher() async {
        await withKnownIssue {
            try await waitForSingleOutput(from: Fail<Int, TestError>(error: TestError.expected).prepend(1))
        }
    }
}
