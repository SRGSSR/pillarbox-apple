//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import Combine
import CoreMedia
import PillarboxCore

private let kMetricsQueue = DispatchQueue(label: "ch.srgssr.player.metrics")

public extension Player {
    /// A publisher delivering metric events associated with the current item.
    ///
    /// All metric events related to the item currently being played, if any, are received upon subscription.
    var metricEventsPublisher: AnyPublisher<[MetricEvent], Never> {
        $tracker
            .map { tracker -> AnyPublisher<[MetricEvent], Never> in
                guard let tracker else { return Just([]).eraseToAnyPublisher() }
                return tracker.metricEventsPublisher
            }
            .switchToLatest()
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    /// Returns the current player metrics, if available.
    ///
    /// Each call to this function might return different results reflecting the most recent metrics available. The
    /// included ``Metrics/increment`` collates data from the entire playback session and is therefore always equal
    /// to ``Metrics/total``.
    ///
    /// > Important: Metrics are reset when toggling external playback.
    func metrics() -> Metrics? {
        properties.metrics()
    }

    /// Returns a periodically updated metrics history associated with the current item.
    ///
    /// - Parameters:
    ///   - interval: The interval at which the history should be updated, according to progress of the current time of
    ///     the timebase.
    ///   - queue: The queue on which values are published.
    ///   - limit: The maximum number of metrics to keep in the history.
    /// - Returns: The publisher.
    ///
    /// Additional non-periodic updates will be published when time jumps or when playback starts or stops. Each
    /// included ``Metrics/increment`` collates data since the entry that precedes it in the history. No updates are
    /// published if no metrics are provided for the item being played.
    ///
    /// > Important: The metrics history is reset when toggling external playback.
    func periodicMetricsPublisher(forInterval interval: CMTime, queue: DispatchQueue = .main, limit: Int = .max) -> AnyPublisher<[Metrics], Never> {
        Publishers.CombineLatest(
            currentPlayerItemPublisher(),
            queuePlayer.publisher(for: \.isExternalPlaybackActive)
        )
        .receiveOnMainThread()
        .map { [queuePlayer] item, _ -> AnyPublisher<[Metrics], Never> in
            guard let item, item.isLoaded else { return Just([]).eraseToAnyPublisher() }
            return Self.periodicMetricsPublisher(for: item, player: queuePlayer, interval: interval, limit: limit)
        }
        .switchToLatest()
        .removeDuplicates()
        .receive(on: queue)
        .eraseToAnyPublisher()
    }
}

private extension Player {
    // Metrics are calculated on a background queue. The pipeline must be built in a nonisolated context, otherwise its
    // closures would be isolated to the main actor and crash.
    nonisolated static func periodicMetricsPublisher(
        for item: AVPlayerItem,
        player: AVPlayer,
        interval: CMTime,
        limit: Int
    ) -> AnyPublisher<[Metrics], Never> {
        Publishers.PeriodicTimePublisher(for: player, interval: interval, queue: kMetricsQueue)
            .compactMap { _ in MetricsState(from: item) }
            .withPrevious(MetricsState.empty)
            .map { $0.current.metrics(from: $0.previous) }
            .scan([]) { ($0 + [$1]).suffix(limit) }
            .prepend([])
            .eraseToAnyPublisher()
    }
}
