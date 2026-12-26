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
    func successWithFailingPublisher() async {
        await withKnownIssue {
            await expectSuccess(from: Fail<Int, TestError>(error: TestError.expected))
        }
    }

    @Test
    func successWithoutCompletion() async {
        await withKnownIssue {
            await expectSuccess(from: PassthroughSubject<Int, Never>(), timeout: .milliseconds(100))
        }
    }

    @Test
    func failure() async {
        await expectFailure(from: Fail<Int, TestError>(error: TestError.expected))
    }

    @Test
    func failureWithExpectedError() async {
        await expectFailure(TestError.expected, from: Fail<Int, TestError>(error: TestError.expected))
    }

    @Test
    func failureWithSuccessfulPublisher() async {
        await withKnownIssue {
            await expectFailure(from: Just(1))
        }
    }

    @Test
    func failureWithOtherError() async {
        await withKnownIssue {
            await expectFailure(TestError.other, from: Fail<Int, TestError>(error: TestError.expected))
        }
    }

    @Test
    func failureWithoutCompletion() async {
        await withKnownIssue {
            await expectFailure(from: PassthroughSubject<Int, TestError>(), timeout: .milliseconds(100))
        }
    }
}
