//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import DequeModule
import Foundation
import os

/// A publisher that delivers upstream events on the main thread, in the order in which they were received.
///
/// Events received on the main thread are delivered synchronously. Events received on other threads are kept until the
/// main thread is available or until another event is received on the main thread, whichever comes first.
struct MainThreadPublisher<Upstream>: Publisher where Upstream: Publisher {
    typealias Output = Upstream.Output
    typealias Failure = Upstream.Failure

    let upstream: Upstream

    func receive<S>(subscriber: S) where S: Subscriber, S.Input == Output, S.Failure == Failure {
        upstream.subscribe(MainThreadSubscription(subscriber: subscriber))
    }
}

extension MainThreadPublisher {
    // Mutable state is protected with a lock. Conformance cannot be checked since the output might not be `Sendable`.
    private final class MainThreadSubscription<S>: Subscriber, Subscription, @unchecked Sendable where S: Subscriber {
        typealias Input = S.Input
        typealias Failure = S.Failure

        private struct State {
            var subscriber: S?
            var upstream: (any Subscription)?
            var values: Deque<Input> = []
            var demand: Subscribers.Demand = .none
            var completion: Subscribers.Completion<Failure>?
        }

        private enum Event {
            case value(Input)
            case completion(Subscribers.Completion<Failure>)
        }

        private let state: OSAllocatedUnfairLock<State>

        init(subscriber: S) {
            state = .init(uncheckedState: .init(subscriber: subscriber))
        }

        func receive(subscription: any Subscription) {
            let subscriber = state.withLockUnchecked { state in
                state.upstream = subscription
                return state.subscriber
            }
            subscriber?.receive(subscription: self)
            subscription.request(.unlimited)
        }

        func receive(_ input: Input) -> Subscribers.Demand {
            state.withLockUnchecked { state in
                guard state.subscriber != nil else { return }
                state.values.append(input)
            }
            deliverOnMainThread()
            return .none
        }

        func receive(completion: Subscribers.Completion<Failure>) {
            state.withLockUnchecked { $0.completion = completion }
            deliverOnMainThread()
        }

        func request(_ demand: Subscribers.Demand) {
            let hasValues = state.withLockUnchecked { state in
                state.demand += demand
                return !state.values.isEmpty
            }
            guard hasValues else { return }
            deliverOnMainThread()
        }

        func cancel() {
            reset().upstream?.cancel()
        }

        // The previous state is returned so that it is released outside the lock, as this might execute arbitrary code.
        @discardableResult
        private func reset() -> State {
            state.withLockUnchecked { state in
                let previousState = state
                state = .init()
                return previousState
            }
        }

        private func deliverOnMainThread() {
            if Thread.isMainThread {
                deliver()
            }
            else {
                DispatchQueue.main.async {
                    self.deliver()
                }
            }
        }

        // Events are extracted one at a time so that order is preserved if their delivery triggers other events.
        private func deliver() {
            while let (subscriber, event) = nextEvent() {
                switch event {
                case let .value(value):
                    let demand = subscriber.receive(value)
                    state.withLockUnchecked { $0.demand += demand }
                case let .completion(completion):
                    reset()
                    subscriber.receive(completion: completion)
                }
            }
        }

        private func nextEvent() -> (S, Event)? {
            state.withLockUnchecked { state in
                guard let subscriber = state.subscriber else { return nil }
                if state.demand > 0, let value = state.values.popFirst() {
                    state.demand -= 1
                    return (subscriber, .value(value))
                }
                else if state.values.isEmpty, let completion = state.completion {
                    return (subscriber, .completion(completion))
                }
                else {
                    return nil
                }
            }
        }
    }
}
