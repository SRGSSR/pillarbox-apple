//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import PillarboxExpectations
import Testing

struct ExpectPublishedTests {
    @Test
    func atLeast() async {
        await expectAtLeastEqualPublished(values: [1, 2], from: [1, 2, 3].publisher)
        await expectAtLeastPublished(values: [1.1, 2.1], from: [1.0, 2.0].publisher, to: beClose(within: 0.2))
    }

    @Test
    func atLeastWhileExecuting() async {
        let subject = PassthroughSubject<Int, Never>()
        await expectAtLeastEqualPublished(values: [1, 2], from: subject) {
            subject.send(1)
            subject.send(2)
        }
    }

    @Test
    func atLeastFailures() async {
        await withKnownIssue {
            await expectAtLeastEqualPublished(values: [1, 3], from: [1, 2].publisher)
        }
        await withKnownIssue {
            await expectAtLeastEqualPublished(values: [1, 2], from: Just(1))
        }
        await withKnownIssue {
            await expectAtLeastPublished(values: [2.0], from: Just(1.0), to: beClose(within: 0.2))
        }
        await withKnownIssue {
            let subject = CurrentValueSubject<Int, Never>(1)
            await expectAtLeastEqualPublished(values: [1, 2], from: subject, timeout: .milliseconds(100))
        }
    }

    @Test
    func only() async {
        await expectOnlyEqualPublished(values: [1, 2], from: [1, 2].publisher)
    }

    @Test
    func onlyFailures() async {
        await withKnownIssue {
            await expectOnlyEqualPublished(values: [1, 2], from: [1, 2, 3].publisher)
        }
        await withKnownIssue {
            await expectOnlyEqualPublished(values: [1, 2], from: Just(1))
        }
        await withKnownIssue {
            let subject = CurrentValueSubject<Int, Never>(1)
            await expectOnlyEqualPublished(values: [1], from: subject, timeout: .milliseconds(100))
        }
        await withKnownIssue {
            let publisher = Fail<Int, TestError>(error: TestError.expected).prepend(1)
            await expectOnlyEqualPublished(values: [1], from: publisher)
        }
    }

    @Test
    func during() async {
        await expectEqualPublished(values: [1, 2], from: [1, 2].publisher, during: .milliseconds(100))
    }

    @Test
    func duringFailures() async {
        await withKnownIssue {
            await expectEqualPublished(values: [1], from: [1, 2].publisher, during: .milliseconds(100))
        }
        await withKnownIssue {
            await expectEqualPublished(values: [1, 2], from: Just(1), during: .milliseconds(100))
        }
    }

    @Test
    func nothing() async {
        await expectNothingPublished(from: Empty<Int, Never>(), during: .milliseconds(100))
    }

    @Test
    func nothingFailure() async {
        await withKnownIssue {
            await expectNothingPublished(from: Just(1), during: .milliseconds(100))
        }
    }

    @Test
    func output() async {
        let output = await collectOutput(from: [1, 2].publisher, during: .milliseconds(100))
        #expect(output == [1, 2])
    }
}
