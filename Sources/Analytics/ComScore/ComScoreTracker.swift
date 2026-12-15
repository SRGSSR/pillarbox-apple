//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import ComScore
import PillarboxPlayer

/// A comScore tracker for streaming.
///
/// This tracker implements streaming measurements according to Mediapulse official specifications.
///
/// Analytics have to be properly started for the tracker to collect data, see ``Analytics/start(with:dataSource:delegate:)``.
public final class ComScoreTracker: PlayerItemTracker {
    private lazy var streamingAnalytics = SCORStreamingAnalytics()
    private var metadata: [String: String] = [:]
    private var rate: Float = -1

    // swiftlint:disable:next missing_docs
    public init(configuration: Void, queue: DispatchQueue) {}

    // swiftlint:disable:next missing_docs
    public func enable(for player: AVPlayer) {
        createPlaybackSession()
    }

    // swiftlint:disable:next missing_docs
    public func updateMetadata(to metadata: [String: String]) {
        guard self.metadata != metadata else { return }
        self.metadata = metadata
        setMetadata(metadata)
    }

    // swiftlint:disable:next missing_docs
    public func updateProperties(to properties: TrackerProperties) {
        guard !metadata.isEmpty else { return }

        AnalyticsListener.capture(streamingAnalytics.configuration())
        streamingAnalytics.setPlaybackPosition(from: properties)

        switch (properties.isSeeking, properties.isBuffering) {
        case (true, true):
            streamingAnalytics.notifySeekStart()
            streamingAnalytics.notifyBufferStart()
        case (true, false):
            streamingAnalytics.notifySeekStart()
            streamingAnalytics.notifyBufferStop()
        case (false, true):
            streamingAnalytics.notifyBufferStart()
        case (false, false):
            streamingAnalytics.notifyBufferStop()
            streamingAnalytics.notifyEvent(with: properties, rate: &rate)
        }

        createPlaybackSessionIfNeeded(with: properties)
    }

    // swiftlint:disable:next missing_docs
    public func updateMetricEvents(to events: [MetricEvent]) {}

    // swiftlint:disable:next missing_docs
    public func disable(with properties: TrackerProperties) {
        streamingAnalytics = SCORStreamingAnalytics()
        rate = -1
    }
}

private extension ComScoreTracker {
    func createPlaybackSession() {
        rate = -1
        streamingAnalytics.createPlaybackSession()
        streamingAnalytics.setMediaPlayerName("Pillarbox")
        streamingAnalytics.setMediaPlayerVersion(Player.version)
        setMetadata(metadata)
    }

    func createPlaybackSessionIfNeeded(with properties: TrackerProperties) {
        guard properties.playbackState == .ended else { return }
        createPlaybackSession()
    }

    func setMetadata(_ metadata: [String: String]) {
        let builder = SCORStreamingContentMetadataBuilder()
        if let globals = Analytics.shared.comScoreGlobals {
            builder.setCustomLabels(globals.labels.merging(metadata) { _, new in new })
        }
        else {
            builder.setCustomLabels(metadata)
        }
        let contentMetadata = SCORStreamingContentMetadata(builder: builder)
        streamingAnalytics.setMetadata(contentMetadata)
    }
}
