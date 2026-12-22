//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import PillarboxExpectations
import PillarboxStreams
import Testing

@MainActor
struct AVPlayerItemMetricEventPublisherTests {
    @Test
    func playableItemAssetMetricEvent() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectOnlyPublished(
            values: [.anyAsset],
            from: item.assetMetricEventPublisher(),
            to: beSimilar()
        )
        withExtendedLifetime(player) {}
    }

    @Test
    func failingItemAssetMetricEvent() async {
        let item = AVPlayerItem(url: Stream.unavailable.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(from: item.assetMetricEventPublisher(), during: .milliseconds(500))
        withExtendedLifetime(player) {}
    }

    @Test
    func playableItemFailureMetricEvent() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(from: item.failureMetricEventPublisher(), during: .milliseconds(500))
        withExtendedLifetime(player) {}
    }

    @Test
    func failingItemFailureMetricEvent() async {
        let item = AVPlayerItem(url: Stream.unavailable.url)
        let player = AVPlayer(playerItem: item)
        await expectOnlyPublished(
            values: [.anyFailure],
            from: item.failureMetricEventPublisher(),
            to: beSimilar()
        )
        withExtendedLifetime(player) {}
    }

    @Test
    func playableItemWarningMetricEvent() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(from: item.warningMetricEventPublisher(), during: .milliseconds(500))
        withExtendedLifetime(player) {}
    }

    @Test
    func playableItemStallMetricEvent() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectNothingPublished(from: item.stallEventPublisher(), during: .milliseconds(500))
        withExtendedLifetime(player) {}
    }
}
