//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine

/// A publisher that delivers output from an asynchronous work unit.
public struct AsyncPublisher<Output, Failure>: Publisher where Failure: Error {
    private let operation: @Sendable () async throws(Failure) -> Output

    /// Creates a publisher from a given asynchronous work unit.
    ///
    /// - Parameter operation: The work unit to perform. The work unit is performed once per subscription, possibly
    ///   concurrently.
    @preconcurrency
    public init(operation: @escaping @Sendable () async throws(Failure) -> Output) {
        self.operation = operation
    }

    // swiftlint:disable:next missing_docs
    public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Failure, S.Input == Output {
        let subscription = AsyncPublisherSubscription(subscriber: subscriber, operation: operation)
        subscriber.receive(subscription: subscription)
    }
}

extension AsyncPublisher {
    // Mutable state is protected with locks. Conformance cannot be checked since the output might not be `Sendable`.
    private final class AsyncPublisherSubscription: Subscription, @unchecked Sendable {
        private let subscriber: RecursiveLock<AnySubscriber<Output, Failure>?>
        private let operation: @Sendable () async throws(Failure) -> Output

        private let buffer = DemandBuffer<Output>()
        private let task: RecursiveLock<Task<Void, Never>?> = .init(initialState: nil)

        init<S>(
            subscriber: S,
            operation: @escaping @Sendable () async throws(Failure) -> Output
        ) where S: Subscriber, S.Input == Output, S.Failure == Failure {
            self.subscriber = .init(initialState: AnySubscriber(subscriber))
            self.operation = operation
        }

        private func send(_ output: Output) {
            process(buffer.append(output))
        }

        private func performOperation() async {
            do {
                let output = try await operation()
                guard let subscriber = subscriber.locked() else { return }
                send(output)
                subscriber.receive(completion: .finished)
            } catch {
                guard let subscriber = subscriber.locked() else { return }
                subscriber.receive(completion: .failure(error))
            }
        }

        func request(_ demand: Subscribers.Demand) {
            task.withLock { task in
                if task == nil {
                    task = Task {
                        await performOperation()
                    }
                }
            }
            process(buffer.request(demand))
        }

        func cancel() {
            task.withLock { task in
                task?.cancel()
                task = nil
            }
            subscriber.setLocked(nil)
        }

        private func process(_ values: [Output]) {
            guard let subscriber = subscriber.locked() else { return }
            values.forEach { value in
                let demand = subscriber.receive(value)
                request(demand)
            }
        }
    }
}
