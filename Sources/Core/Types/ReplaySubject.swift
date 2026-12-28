//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import DequeModule

/// A subject that stores a number of recent values into a buffer.
///
/// Upon subscription, new subscribers automatically receive recent values available from the buffer, as well as
/// any relevant completion.
public final class ReplaySubject<Output, Failure>: Subject where Failure: Error {
    private let buffer: LimitedBuffer<Output>

    private let subscriptions: RecursiveLock<[ReplaySubscription]> = .init(initialState: [])
    private let completion: RecursiveLock<Subscribers.Completion<Failure>?> = .init(initialState: nil)

    /// For use in tests only.
    var isEmpty: Bool {
        subscriptions.withLock(\.isEmpty)
    }

    /// Creates a subject able to buffer the provided number of values.
    ///
    /// - Parameter bufferSize: The buffer size.
    public init(bufferSize: Int) {
        buffer = .init(size: bufferSize)
    }

    // swiftlint:disable:next missing_docs
    public func send(_ value: Output) {
        let subscriptions = subscriptions.withLock { subscriptions -> [ReplaySubscription] in
            guard completion.locked() == nil else { return [] }
            buffer.append(value)
            subscriptions.forEach { subscription in
                subscription.append(value)
            }
            return subscriptions
        }
        subscriptions.forEach { subscription in
            subscription.send()
        }
    }

    // swiftlint:disable:next missing_docs
    public func send(completion: Subscribers.Completion<Failure>) {
        let subscriptions = subscriptions.withLock { subscriptions -> [ReplaySubscription] in
            guard self.completion.locked() == nil else { return [] }
            self.completion.setLocked(completion)
            return subscriptions
        }
        subscriptions.forEach { subscription in
            subscription.send(completion: completion)
        }
    }

    // swiftlint:disable:next missing_docs
    public func send(subscription: Subscription) {
        subscription.request(.unlimited)
    }

    // swiftlint:disable:next missing_docs
    public func receive<S>(subscriber: S) where S: Subscriber, S.Input == Output, S.Failure == Failure {
        let subscription = ReplaySubscription(subscriber: subscriber) { [weak self] subscription in
            self?.removeSubscription(subscription)
        }
        // Register the subscription before replaying values so that no event sent in the meantime is lost.
        let completion = subscriptions.withLock { subscriptions in
            buffer.values.forEach { value in
                subscription.append(value)
            }
            subscriptions.append(subscription)
            return completion.locked()
        }
        subscriber.receive(subscription: subscription)
        if let completion {
            subscription.send(completion: completion)
        }
    }

    private func removeSubscription(_ subscription: ReplaySubscription) {
        subscriptions.withLock { subscriptions in
            subscriptions.removeAll { $0 === subscription }
        }
    }
}

extension ReplaySubject: Sendable where Output: Sendable {}

extension ReplaySubject {
    final class ReplaySubscription: Subscription {
        private let subscriber: RecursiveLock<AnySubscriber<Output, Failure>?>
        private let onCancel: RecursiveLock<((ReplaySubscription) -> Void)?>

        private let buffer = DemandBuffer<Output>()
        private let pendingValues: RecursiveLock<Deque<Output>> = .init(initialState: [])

        init<S>(subscriber: S, onCancel: @escaping (ReplaySubscription) -> Void) where S: Subscriber, S.Input == Output, S.Failure == Failure {
            self.subscriber = .init(initialState: AnySubscriber(subscriber))
            self.onCancel = .init(initialState: onCancel)
        }

        func request(_ demand: Subscribers.Demand) {
            update(with: demand)
            send()
        }

        func append(_ value: Output) {
            pendingValues.withLock { pendingValues in
                pendingValues += buffer.append(value)
            }
        }

        // Values are extracted one at a time so that order and cancellation are respected if their delivery triggers
        // other events.
        func send() {
            while let subscriber = subscriber.locked(), let value = pendingValues.withLock({ $0.popFirst() }) {
                update(with: subscriber.receive(value))
            }
        }

        func send(completion: Subscribers.Completion<Failure>) {
            send()
            guard let subscriber = subscriber.locked() else { return }
            subscriber.receive(completion: completion)
        }

        func cancel() {
            subscriber.setLocked(nil)
            onCancel.withLock { [weak self] onCancel in
                if let self {
                    onCancel?(self)
                }
                onCancel = nil
            }
        }

        private func update(with demand: Subscribers.Demand) {
            pendingValues.withLock { pendingValues in
                pendingValues += buffer.request(demand)
            }
        }
    }
}
