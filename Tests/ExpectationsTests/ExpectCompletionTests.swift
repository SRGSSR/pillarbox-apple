//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import PillarboxExpectations
import Testing

struct ExpectCompletionTests {
    @Test
    func success() async {
        await expectSuccess(from: Just(1))
    }

    @Test
    func successFailures() async {
        await withKnownIssue {
            await expectSuccess(from: Fail<Int, TestError>(error: TestError.expected))
        }
        await withKnownIssue {
            await expectSuccess(from: PassthroughSubject<Int, Never>(), timeout: .milliseconds(100))
        }
    }

    @Test
    func failure() async {
        let publisher = Fail<Int, TestError>(error: TestError.expected)
        await expectFailure(from: publisher)
        await expectFailure(TestError.expected, from: publisher)
    }

    @Test
    func failureFailures() async {
        await withKnownIssue {
            await expectFailure(from: Just(1))
        }
        await withKnownIssue {
            await expectFailure(TestError.other, from: Fail<Int, TestError>(error: TestError.expected))
        }
        await withKnownIssue {
            await expectFailure(from: PassthroughSubject<Int, TestError>(), timeout: .milliseconds(100))
        }
    }
}
