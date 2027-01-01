//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation

// Borrowed from https://stackoverflow.com/a/67133582/760435
public extension Publisher {
    /// Includes the current element as well as the previous element from the upstream publisher in a tuple where the
    /// previous element is optional.
    ///
    /// - Returns: A publisher of a tuple of the previous and current elements from the upstream publisher.
    ///
    /// The first time the upstream publisher emits an element, the previous element will be `nil`.
    ///
    /// ```swift
    /// let range = (1...5)
    /// cancellable = range.publisher
    ///     .withPrevious()
    ///     .sink { print ("(\($0.previous), \($0.current))", terminator: " ") }
    /// // Prints: "(nil, 1) (Optional(1), 2) (Optional(2), 3) (Optional(3), 4) (Optional(4), 5) ".
    /// ```
    func withPrevious() -> AnyPublisher<(previous: Output?, current: Output), Failure> {
        scan(Optional<(Output?, Output)>.none) { ($0?.1, $1) }
            .compactMap(\.self)
            .eraseToAnyPublisher()
    }

    /// Includes the current element as well as the previous element from the upstream publisher in a tuple where the
    /// previous element is not optional.
    ///
    /// - Parameter initialPreviousValue: The initial value to use as the previous value when the upstream publisher
    ///   emits for the first time.
    /// - Returns: A publisher of a tuple of the previous and current elements from the upstream publisher.
    ///
    /// The first time the upstream publisher emits an element, the previous element will be the `initialPreviousValue`.
    ///
    /// ```swift
    /// let range = (1...5)
    /// cancellable = range.publisher
    ///     .withPrevious(0)
    ///     .sink { print ("(\($0.previous), \($0.current))", terminator: " ") }
    /// // Prints: "(0, 1) (1, 2) (2, 3) (3, 4) (4, 5) ".
    /// ```
    func withPrevious(_ initialPreviousValue: Output) -> AnyPublisher<(previous: Output, current: Output), Failure> {
        scan((initialPreviousValue, initialPreviousValue)) { ($0.1, $1) }.eraseToAnyPublisher()
    }
}

public extension Publisher {
    /// Captures an object weakly and provides one of its properties as additional output.
    ///
    /// - Parameters:
    ///   - other: The object to weakly capture.
    ///   - keyPath: The key path for which to provide values.
    /// - Returns: A publisher combining the original output with values from the weakly captured object at the
    ///   specified key path.
    ///
    /// Does not emit when the object is `nil`.
    func weakCapture<T, V>(_ other: T?, at keyPath: KeyPath<T, V>) -> AnyPublisher<(Output, V), Failure> where T: AnyObject {
        compactMap { [weak other] output -> (Output, V)? in
            guard let other else { return nil }
            return (output, other[keyPath: keyPath])
        }
        .eraseToAnyPublisher()
    }

    /// Captures an object weakly and provides it as additional output.
    ///
    /// - Parameter other: The object to weakly capture.
    /// - Returns: A publisher combining the original output with the weakly captured object (if not `nil`).
    ///
    /// Does not emit when the object is `nil`.
    func weakCapture<T>(_ other: T?) -> AnyPublisher<(Output, T), Failure> where T: AnyObject {
        weakCapture(other, at: \T.self)
    }
}

public extension Publisher {
    /// Safely receives elements from the upstream on the main thread.
    ///
    /// - Returns: A publisher delivering elements on the main thread.
    func receiveOnMainThread() -> AnyPublisher<Output, Failure> {
        // FIXME: Some events are not delivered correctly:
        //   - Completions (failures included) are delivered on the thread on which they are received. Handling them in a
        //     closure isolated to the main actor crashes if this happens in the background.
        //   - Values received in the background can be delivered after more recent values received on the main thread.
        //   - A failure can be delivered before values received earlier in the background, which are then lost.
        //   - Values received in the background can still be delivered after cancellation.
        flatMap { output in
            // `receive(on: DispatchQueue.main)` defers execution if already on the main thread. Do nothing in this case.
            if Thread.isMainThread {
                return Just(output)
                    .eraseToAnyPublisher()
            }
            else {
                return Just(output)
                    .receive(on: DispatchQueue.main)
                    .eraseToAnyPublisher()
            }
        }
        .eraseToAnyPublisher()
    }

    /// Delays delivery of all output to the downstream receiver by a specified amount of time on a particular scheduler.
    ///
    /// - Parameters:
    ///   - interval: The amount of time to delay.
    ///   - tolerance: The allowed tolerance in delivering delayed events. The `Delay` publisher may deliver elements
    ///     this much sooner or later than the interval specifies.
    ///   - scheduler: The scheduler to deliver the delayed events.
    ///   - options: Options relevant to the scheduler’s behavior.
    /// - Returns: A publisher that delays delivery of elements and completion to the downstream receiver.
    ///
    /// If the `interval` is zero, the value is published synchronously, not on the specified scheduler.
    func delayIfNeeded<S>(
        for interval: S.SchedulerTimeType.Stride,
        tolerance: S.SchedulerTimeType.Stride? = nil,
        scheduler: S,
        options: S.SchedulerOptions? = nil
    ) -> AnyPublisher<Output, Failure> where S: Scheduler {
        flatMap { output in
            if interval != 0 {
                return Just(output)
                    .delay(for: interval, tolerance: tolerance, scheduler: scheduler, options: options)
                    .eraseToAnyPublisher()
            }
            else {
                return Just(output).eraseToAnyPublisher()
            }
        }
        .eraseToAnyPublisher()
    }
}

public extension Publisher {
    /// Slices a publisher output to emit equatable values found at a specific path downstream, removing any duplicates
    /// in the process.
    ///
    /// - Parameter keyPath: The key path to extract.
    /// - Returns: A publisher emitting values at the specified key path.
    func slice<T>(at keyPath: KeyPath<Output, T>) -> AnyPublisher<T, Failure> where T: Equatable {
        map(keyPath)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    /// Makes the upstream publisher wait until a second signal publisher emits some value.
    ///
    /// - Parameter signal: The signal publisher.
    /// - Returns: A publisher emitting values after the signal publisher emits a value.
    func wait<S>(untilOutputFrom signal: S) -> AnyPublisher<Output, Failure> where S: Publisher, S.Failure == Never {
        prepend(
            Empty(completeImmediately: false)
                .prefix(untilOutputFrom: signal)
        )
        .eraseToAnyPublisher()
    }

    /// Makes the upstream publisher fail if a second signal publisher emits some value.
    ///
    /// - Parameters:
    ///   - signal: The signal publisher.
    ///   - error: The error to report on failure.
    /// - Returns: A publisher emitting values until the signal publisher emits a value, which leads to the publisher
    ///   completing with an error.
    func fail<S>(onOutputFrom signal: S, with error: Failure) -> AnyPublisher<Output, Failure> where S: Publisher, S.Failure == Never {
        let completionTrigger = PassthroughSubject<Void, Never>()
        // swiftlint:disable:next trailing_closure
        return handleEvents(receiveCompletion: { _ in completionTrigger.send(()) })
            .merge(
                with: signal.first()
                    .prefix(untilOutputFrom: completionTrigger)
                    .map { _ in Fail<Output, Failure>(error: error) }
                    .switchToLatest()
            )
            .eraseToAnyPublisher()
    }
}

// Borrowed from https://www.swiftbysundell.com/articles/combine-self-cancellable-memory-management/
public extension Publisher where Failure == Never {
    /// Assigns each element from a publisher to a property on a weak object.
    ///
    /// - Parameters:
    ///   - keyPath: A key path that indicates the property to assign.
    ///   - object: The object that contains the property. The subscriber assigns the object’s property every time it
    ///     receives a new value.
    /// - Returns: An `AnyCancellable` instance which can be used to cancel the subscription.
    func weakAssign<T>(to keyPath: ReferenceWritableKeyPath<T, Output>, on object: T) -> AnyCancellable where T: AnyObject {
        sink { [weak object] value in
            object?[keyPath: keyPath] = value
        }
    }
}

public extension Publisher {
    /// Shares the output (including recent values) of an upstream publisher with multiple subscribers.
    ///
    /// - Parameter bufferSize: The maximum number of values that must be buffered.
    ///
    /// Upon subscription, new subscribers automatically receive recent values available from the buffer, as well as
    /// any relevant completion.
    func share(replay bufferSize: Int) -> AnyPublisher<Output, Failure> {
        multicast(subject: ReplaySubject(bufferSize: bufferSize))
            .autoconnect()
            .eraseToAnyPublisher()
    }
}

public extension Publisher {
    /// Adds time interval information to the upstream output.
    ///
    /// - Parameter clock: The clock to use.
    /// - Returns: A publisher that emits elements produced upstream, associated with time interval information between
    ///   consecutive elements.
    func withInterval<C>(clock: C = .continuous) -> AnyPublisher<(output: Output, interval: ClockInterval<C>), Failure> where C: Clock {
        map { ($0, clock.now) }
            .withPrevious((output: Optional<Output>.none, instant: clock.now))
            .compactMap { previous, current in
                guard let output = current.output else { return nil }
                return (output, ClockInterval(start: previous.instant, duration: previous.instant.duration(to: current.instant)))
            }
            .eraseToAnyPublisher()
    }

    /// Measures the time interval between consecutive outputs.
    ///
    /// - Parameter clock: The clock to use.
    /// - Returns: A publisher that emits elements representing the time interval between the elements it receives.
    func measureInterval<C>(clock: C = .continuous) -> AnyPublisher<ClockInterval<C>, Failure> where C: Clock {
        withInterval(clock: clock)
            .map(\.interval)
            .eraseToAnyPublisher()
    }
}
