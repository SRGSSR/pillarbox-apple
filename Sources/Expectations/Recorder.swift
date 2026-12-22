//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation

/// Subscribes to a publisher upon creation and records everything it delivers, on any thread.
final class Recorder<Output, Failure>: @unchecked Sendable where Failure: Error {
    private let lock = NSLock()
    private var _values: [Output] = []
    private var _completion: Subscribers.Completion<Failure>?
    private var cancellable: AnyCancellable?

    var values: [Output] {
        lock.withLock { _values }
    }

    var completion: Subscribers.Completion<Failure>? {
        lock.withLock { _completion }
    }

    init<P>(_ publisher: P) where P: Publisher, P.Output == Output, P.Failure == Failure {
        cancellable = publisher.sink { [weak self] completion in
            self?.record(completion)
        } receiveValue: { [weak self] value in
            self?.record(value)
        }
    }

    func cancel() {
        cancellable?.cancel()
    }

    private func record(_ value: Output) {
        lock.withLock { _values.append(value) }
    }

    private func record(_ completion: Subscribers.Completion<Failure>) {
        lock.withLock { _completion = completion }
    }
}
