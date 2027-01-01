//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import Combine

/// A tracker mock which only publishes updates received on its queue.
final class TrackerUpdateMock: PlayerItemTracker {
    typealias StatePublisher = PassthroughSubject<State, Never>

    enum State: Equatable {
        case enabled
        case disabled
        case updatedMetadata(PlayerMetadata)
        case updatedProperties
    }

    struct Configuration {
        let statePublisher: StatePublisher
    }

    private let configuration: Configuration
    private let queueKey = DispatchSpecificKey<Void>()

    init(configuration: Configuration, queue: DispatchQueue) {
        self.configuration = configuration
        queue.setSpecific(key: queueKey, value: ())
    }

    func enable(for player: AVPlayer) {
        send(.enabled)
    }

    func updateMetadata(to metadata: PlayerMetadata) {
        send(.updatedMetadata(metadata))
    }

    func updateProperties(to properties: TrackerProperties) {
        send(.updatedProperties)
    }

    func updateMetricEvents(to events: [MetricEvent]) {}

    func disable(with properties: TrackerProperties) {
        send(.disabled)
    }

    private func send(_ state: State) {
        guard DispatchQueue.getSpecific(key: queueKey) != nil else { return }
        configuration.statePublisher.send(state)
    }
}

extension TrackerUpdateMock {
    static func adapter(statePublisher: StatePublisher) -> TrackerAdapter<PlayerMetadata> {
        adapter(configuration: Configuration(statePublisher: statePublisher), mapper: \.self)
    }
}
