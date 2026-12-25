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
final class MainThreadPublisherTests {
    private let subject = PassthroughSubject<Int, any Error>()
    private var values: [Int] = []
    private var isFailed = false
    private var cancellables = Set<AnyCancellable>()

    /// Sends a value from a background thread, blocking the main thread until sent.
    private func sendInBackground(_ value: Int) {
        nonisolated(unsafe) let subject = subject
        let group = DispatchGroup()
        DispatchQueue.global().async(group: group) {
            subject.send(value)
        }
        group.wait()
    }

    private func subscribe(receiveValue: @escaping (Int) -> Void = { _ in }) {
        subject
            .receiveOnMainThread()
            .sink { [weak self] completion in
                guard case .failure = completion else { return }
                self?.isFailed = true
            } receiveValue: { [weak self] value in
                #expect(Thread.isMainThread)
                self?.values.append(value)
                receiveValue(value)
            }
            .store(in: &cancellables)
    }

    @Test
    func orderIsPreservedBetweenThreads() async {
        subscribe()
        sendInBackground(1)
        sendInBackground(2)
        #expect(values.isEmpty)
        subject.send(3)
        #expect(values == [1, 2, 3])
        sendInBackground(4)
        await expectEventually(self.values, equals: [1, 2, 3, 4])
    }

    @Test
    func orderIsPreservedWhenDeliveryTriggersOtherValues() {
        subscribe { [subject] value in
            guard value == 1 else { return }
            subject.send(4)
        }
        sendInBackground(1)
        sendInBackground(2)
        subject.send(3)
        #expect(values == [1, 2, 3, 4])
    }

    @Test
    func pendingValuesAreDeliveredBeforeFailure() {
        subscribe()
        sendInBackground(1)
        subject.send(completion: .failure(TestError()))
        #expect(values == [1])
        #expect(isFailed)
    }

    @Test
    func pendingValuesAreDiscardedWhenCancelled() async {
        subscribe()
        sendInBackground(1)
        cancellables.removeAll()
        await expectAlways(self.values.isEmpty, during: .milliseconds(100))
    }

    @Test
    func cancellationDuringDelivery() {
        [1, 2, 3].publisher
            .receiveOnMainThread()
            .prefix(2)
            .sink { [weak self] value in
                self?.values.append(value)
            }
            .store(in: &cancellables)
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
        var object: NSObject? = .init()
        weak let weakObject = object
        subject
            .receiveOnMainThread()
            .sink { _ in } receiveValue: { [object] _ in _ = object }
            .store(in: &cancellables)
        object = nil
        #expect(weakObject != nil)
        cancellables.removeAll()
        #expect(weakObject == nil)
    }
}
