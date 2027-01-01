//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import Combine
import PillarboxCore

private struct _BoundaryTimePublisher: Publisher {
    typealias Output = Void
    typealias Failure = Never

    private let player: AVPlayer
    private let times: [CMTime]
    private let queue: DispatchQueue

    init(player: AVPlayer, times: [CMTime], queue: DispatchQueue) {
        self.player = player
        self.times = times
        self.queue = queue
    }

    func receive<S>(subscriber: S) where S: Subscriber, S.Input == Output, S.Failure == Failure {
        let subscription = BoundaryTimeSubscription(subscriber: subscriber, player: player, times: times, queue: queue)
        subscriber.receive(subscription: subscription)
    }
}

extension Publishers {
    static func BoundaryTimePublisher(for player: AVPlayer, times: [CMTime], queue: DispatchQueue = .main) -> AnyPublisher<Void, Never> {
        _BoundaryTimePublisher(player: player, times: times, queue: queue)
            .eraseToAnyPublisher()
    }
}

private extension _BoundaryTimePublisher {
    final class BoundaryTimeSubscription: Subscription, Sendable {
        private let subscriber: RecursiveLock<AnySubscriber<Output, Failure>?>
        private let player: AVPlayer
        private let times: [CMTime]
        private let queue: DispatchQueue

        private let buffer = DemandBuffer<Void>()
        private let timeObserver: RecursiveLock<Any?> = .init(initialState: nil)

        init<S>(subscriber: S, player: AVPlayer, times: [CMTime], queue: DispatchQueue) where S: Subscriber, S.Input == Output, S.Failure == Failure {
            self.subscriber = .init(initialState: AnySubscriber(subscriber))
            self.player = player
            self.times = times
            self.queue = queue
        }

        func request(_ demand: Subscribers.Demand) {
            timeObserver.withLock { timeObserver in
                if timeObserver == nil {
                    timeObserver = player.addBoundaryTimeObserver(forTimes: times.map { NSValue(time: $0) }, queue: queue) { [weak self] in
                        self?.send()
                    }
                }
            }
            process(buffer.request(demand))
        }

        private func send() {
            process(buffer.append(()))
        }

        func cancel() {
            timeObserver.withLock { timeObserver in
                if let timeObserver {
                    player.removeTimeObserver(timeObserver)
                }
                timeObserver = nil
            }
            subscriber.setLocked(nil)
        }

        private func process(_ values: [Void]) {
            guard let subscriber = subscriber.locked() else { return }
            values.forEach { value in
                let demand = subscriber.receive(value)
                request(demand)
            }
        }
    }
}
