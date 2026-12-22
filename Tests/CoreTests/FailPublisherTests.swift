//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import PillarboxExpectations
import Testing

private struct CancellationError: Error {}

struct FailPublisherTests {
    @Test
    func noFailOnOutput() async {
        let signal = PassthroughSubject<Void, Never>()
        let subject = PassthroughSubject<String, CancellationError>()
        let publisher = subject
            .fail(onOutputFrom: signal, with: CancellationError())
        await expectEqualPublished(values: ["A", "B"], from: publisher, during: .milliseconds(100)) {
            subject.send("A")
            subject.send("B")
        }
    }

    @Test
    func failOnOutput() async {
        let signal = PassthroughSubject<Void, Never>()
        let subject = PassthroughSubject<String, CancellationError>()
        let publisher = subject
            .fail(onOutputFrom: signal, with: CancellationError())
        await expectFailure(CancellationError(), from: publisher) {
            signal.send(())
        }
    }

    @Test
    func valuesPublishedAfterFailure() async {
        let signal = PassthroughSubject<Void, Never>()
        let subject = PassthroughSubject<String, CancellationError>()
        let publisher = subject
            .fail(onOutputFrom: signal, with: CancellationError())
        let values = await collectOutput(from: publisher, during: .milliseconds(100)) {
            subject.send("A")
            subject.send("B")
            signal.send(())
            subject.send("C")
        }
        #expect(values == ["A", "B"])
    }

    @Test
    func completionWithoutFailure() async {
        let signal = PassthroughSubject<Void, Never>()
        let subject = PassthroughSubject<String, CancellationError>()
        let publisher = subject
            .fail(onOutputFrom: signal, with: CancellationError())

        await expectSuccess(from: publisher) {
            subject.send(completion: .finished)
        }
    }
}
