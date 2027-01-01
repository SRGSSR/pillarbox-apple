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
    func atLeastEqual() async {
        await expectAtLeastEqualPublished(values: [1, 2], from: [1, 2, 3].publisher)
    }

    @Test
    func atLeastSatisfying() async {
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
    func atLeastWithDifferentValue() async {
        await withKnownIssue {
            await expectAtLeastEqualPublished(values: [1, 3], from: [1, 2].publisher)
        }
    }

    @Test
    func atLeastWithMissingValue() async {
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
    func onlyWithExtraValue() async {
        await withKnownIssue {
            await expectOnlyEqualPublished(values: [1, 2], from: [1, 2, 3].publisher)
        }
    }

    @Test
    func onlyWithFailingPublisher() async {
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
    func duringWithExtraValue() async {
        await withKnownIssue {
            await expectEqualPublished(values: [1], from: [1, 2].publisher, during: .milliseconds(100))
        }
    }

    @Test
    func nothing() async {
        await expectNothingPublished(from: Empty<Int, Never>(), during: .milliseconds(100))
    }

    @Test
    func nothingWithValue() async {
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
