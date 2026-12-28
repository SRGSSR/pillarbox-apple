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

private struct TestError: Error {}

@MainActor
struct MainThreadPublisherTests {
    @Test
    func orderIsPreservedBetweenThreads() async {
        let subject = PassthroughSubject<Int, Never>()
        await expectAtLeastEqualPublished(values: [1, 2, 3, 4], from: subject.receiveOnMainThread()) {
            subject.sendInBackground(1)
            subject.sendInBackground(2)
            subject.send(3)
            subject.sendInBackground(4)
        }
    }

    @Test
    func orderIsPreservedWhenDeliveryTriggersOtherValues() {
        let subject = PassthroughSubject<Int, Never>()
        var values = [Int]()
        let cancellable = subject
            .receiveOnMainThread()
            .sink { value in
                values.append(value)
                if value == 1 {
                    subject.send(4)
                }
            }
        subject.sendInBackground(1)
        subject.sendInBackground(2)
        subject.send(3)
        #expect(values == [1, 2, 3, 4])
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func pendingValuesAreDeliveredBeforeFailure() {
        let subject = PassthroughSubject<Int, any Error>()
        var events = [String]()
        let cancellable = subject
            .receiveOnMainThread()
            .sink { completion in
                guard case .failure = completion else { return }
                events.append("failure")
            } receiveValue: { value in
                events.append("\(value)")
            }
        subject.sendInBackground(1)
        subject.send(completion: .failure(TestError()))
        #expect(events == ["1", "failure"])
        withExtendedLifetime(cancellable) {}
    }

    @Test
    func pendingValuesAreDiscardedWhenCancelled() async {
        let subject = PassthroughSubject<Int, Never>()
        var subscription: (any Subscription)?
        var values = [Int]()
        subject
            .receiveOnMainThread()
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { subscription = $0 },
                receiveValue: { value in
                    values.append(value)
                    return .none
                }
            ))
        subscription?.request(.unlimited)
        subject.sendInBackground(1)
        subscription?.cancel()
        await expectAlways(values.isEmpty, during: .milliseconds(100))
    }

    @Test
    func cancellationDuringDelivery() {
        let subject = PassthroughSubject<Int, Never>()
        var subscription: (any Subscription)?
        var values = [Int]()
        subject
            .receiveOnMainThread()
            .subscribe(AnySubscriber<Int, Never>(
                receiveSubscription: { subscription = $0 },
                receiveValue: { value in
                    values.append(value)
                    if value == 2 {
                        subscription?.cancel()
                    }
                    return .none
                }
            ))
        subscription?.request(.unlimited)
        subject.sendInBackground(1)
        subject.sendInBackground(2)
        subject.send(3)
        #expect(values == [1, 2])
    }

    @Test
    func limitedDemand() async {
        let publisher = [1, 2, 3].publisher
            .receiveOnMainThread()
            .flatMap(maxPublishers: .max(1)) { value in
                Just(value).delay(for: .milliseconds(10), scheduler: DispatchQueue.main)
            }
        await expectOnlyEqualPublished(values: [1, 2, 3], from: publisher)
    }

    @Test
    func deallocation() {
        let subject = PassthroughSubject<Int, Never>()
        var object: NSObject? = .init()
        weak let weakObject = object
        let cancellable = subject
            .receiveOnMainThread()
            .sink { [object] _ in _ = object }
        object = nil
        #expect(weakObject != nil)
        cancellable.cancel()
        #expect(weakObject == nil)
    }
}

private extension PassthroughSubject {
    /// Sends a value from a background thread, blocking the current thread until sent.
    func sendInBackground(_ value: Output) where Output: Sendable {
        nonisolated(unsafe) let subject = self
        let group = DispatchGroup()
        DispatchQueue.global().async(group: group) {
            subject.send(value)
        }
        group.wait()
    }
}
