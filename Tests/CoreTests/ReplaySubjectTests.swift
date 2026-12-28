//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxCore

import Combine
import Foundation
import PillarboxExpectations
import Testing

struct ReplaySubjectTests {
    @Test
    func emptyBufferOfZero() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 0)
        await expectNothingPublished(from: subject, during: .milliseconds(100))
    }

    @Test
    func emptyBufferOfTwo() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        await expectNothingPublished(from: subject, during: .milliseconds(100))
    }

    @Test
    func filledBufferOfZero() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 0)
        subject.send(1)
        await expectNothingPublished(from: subject, during: .milliseconds(100))
    }

    @Test
    func filledBufferOfTwo() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)
        subject.send(3)
        await expectAtLeastEqualPublished(values: [2, 3], from: subject)
    }

    @Test
    func newValuesWithBufferOfZero() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 0)
        subject.send(1)
        await expectAtLeastEqualPublished(values: [2, 3], from: subject) {
            subject.send(2)
            subject.send(3)
        }
    }

    @Test
    func newValuesWithBufferOfTwo() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)
        subject.send(3)
        await expectAtLeastEqualPublished(values: [2, 3, 4, 5], from: subject) {
            subject.send(4)
            subject.send(5)
        }
    }

    @Test
    func multipleSubscribers() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)
        subject.send(3)
        await expectAtLeastEqualPublished(values: [2, 3], from: subject)
        await expectAtLeastEqualPublished(values: [2, 3], from: subject)
    }

    @Test
    func subscriptionRelease() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 1)
        subject.send(1)

        _ = subject.sink { _ in }

        #expect(subject.isEmpty)
    }

    @Test
    func newValuesWithMultipleSubscribers() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)
        subject.send(3)
        await expectAtLeastEqualPublished(values: [2, 3, 4], from: subject) {
            subject.send(4)
        }
        await expectAtLeastEqualPublished(values: [3, 4], from: subject)
    }

    @Test
    func completion() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        await expectOnlyEqualPublished(values: [1], from: subject) {
            subject.send(1)
            subject.send(completion: .finished)
        }
    }

    @Test
    func noValueAfterCompletion() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(completion: .finished)
        subject.send(2)
        await expectAtLeastEqualPublished(values: [1], from: subject)
    }

    @Test
    func completionWithMultipleSubscribers() async {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        await expectOnlyEqualPublished(values: [1], from: subject) {
            subject.send(1)
            subject.send(completion: .finished)
        }
        await expectOnlyEqualPublished(values: [1], from: subject)
    }

    @Test
    func requestLessValuesThanAvailable() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 3)
        subject.send(1)
        subject.send(2)
        subject.send(3)

        var results = [Int]()
        subject
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { subscription in
                    subscription.request(.max(2))
                },
                receiveValue: { value in
                    results.append(value)
                    return .none
                },
                receiveCompletion: { _ in }
            ))
        #expect(results == [1, 2])
    }

    @Test
    func deliveryOrderWhenReceivingSeveralValuesAtOnce() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)

        var subscription: (any Subscription)?
        var results = [Int]()
        subject
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { subscription = $0 },
                receiveValue: { value in
                    results.append(value)
                    if value == 1 {
                        subject.send(3)
                    }
                    return .none
                },
                receiveCompletion: { _ in }
            ))
        subscription?.request(.unlimited)
        #expect(results == [1, 2, 3])
    }

    @Test
    func cancellationWhenReceivingSeveralValuesAtOnce() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)

        var subscription: (any Subscription)?
        var results = [Int]()
        subject
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { subscription = $0 },
                receiveValue: { value in
                    results.append(value)
                    subscription?.cancel()
                    return .none
                },
                receiveCompletion: { _ in }
            ))
        subscription?.request(.unlimited)
        #expect(results == [1])
    }

    @Test
    func valueSentWhileReplaying() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 1)
        subject.send(1)

        var results = [Int]()
        let cancellable = subject.sink { value in
            results.append(value)
            if value == 1 {
                subject.send(2)
            }
        }
        #expect(results == [1, 2])
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func completionSentWhileReplaying() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 2)
        subject.send(1)
        subject.send(2)

        var results = [String]()
        subject
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { $0.request(.unlimited) },
                receiveValue: { value in
                    results.append("\(value)")
                    if value == 1 {
                        subject.send(completion: .finished)
                    }
                    return .none
                },
                receiveCompletion: { _ in results.append("finished") }
            ))
        #expect(results == ["1", "2", "finished"])
    }

    @Test
    func threadSafety() {
        let replaySubject = ReplaySubject<Int, Never>(bufferSize: 3)
        for i in 0..<100 {
            DispatchQueue.global().async {
                replaySubject.send(i)
            }
        }
    }

    @Test
    func deliveryOrderInRecursiveScenario() {
        let subject = ReplaySubject<Int, Never>(bufferSize: 1)
        var cancellables = Set<AnyCancellable>()

        var values: [String] = []

        subject.sink { i in
            values.append("A\(i)")
        }
        .store(in: &cancellables)

        subject.sink { i in
            values.append("B\(i)")
            if i == 1 {
                subject.send(2)
            }
        }
        .store(in: &cancellables)

        subject.sink { i in
            values.append("C\(i)")
        }
        .store(in: &cancellables)

        subject.send(1)
        #expect(values == ["A1", "B1", "A2", "B2", "C1", "C2"])
    }
}
