//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFoundation
import CoreMedia
import PillarboxStreams
import Testing

private struct AnyError: Error {}

@MainActor
struct PlaybackConfigurationTests {
    @Test
    func defaultValues() {
        let configuration = PlaybackConfiguration()
        #expect(configuration.position.time == .zero)
        #expect(!configuration.automaticallyPreservesTimeOffsetFromLive)
        #expect(configuration.preferredForwardBufferDuration == 0)
    }

    @Test
    func customValues() {
        let time = CMTime(value: 7, timescale: 1)
        let configuration = PlaybackConfiguration(
            position: at(time),
            automaticallyPreservesTimeOffsetFromLive: true,
            preferredForwardBufferDuration: 11
        )
        #expect(configuration.position.time == time)
        #expect(configuration.automaticallyPreservesTimeOffsetFromLive)
        #expect(configuration.preferredForwardBufferDuration == 11)
    }

    @Test
    func applyToPlayerItem() {
        let time = CMTime(value: 7, timescale: 1)
        let configuration = PlaybackConfiguration(
            position: at(time),
            automaticallyPreservesTimeOffsetFromLive: true,
            preferredForwardBufferDuration: 11
        )
        let playerItem = AVPlayerItem(url: Stream.onDemand.url)
        configuration.apply(to: playerItem, metadata: .init(), resumeState: nil)
        #expect(playerItem.currentTime() == time)
        #expect(playerItem.automaticallyPreservesTimeOffsetFromLive)
        #expect(playerItem.preferredForwardBufferDuration == 11)
    }

    @Test
    func applyToPlayerItemWithPositionInBlockedTimeRange() {
        let blockedTimeRangeEnd = CMTime(value: 17, timescale: 1)
        let configuration = PlaybackConfiguration(position: at(.init(value: 7, timescale: 1)))
        let playerItem = AVPlayerItem(url: Stream.onDemand.url)
        configuration.apply(
            to: playerItem,
            metadata: .init(timeRanges: [
                .init(kind: .blocked, start: .init(value: 2, timescale: 1), end: blockedTimeRangeEnd)
            ]),
            resumeState: nil
        )
        #expect(playerItem.currentTime() == blockedTimeRangeEnd)
    }

    @Test
    func applyToPlayerItemWithMatchingResumeState() {
        let configuration = PlaybackConfiguration(position: at(.init(value: 7, timescale: 1)))
        let id = UUID()
        let playerItem = AVPlayerItem(url: Stream.onDemand.url).withId(id)
        let resumePosition = CMTime(value: 14, timescale: 1)
        configuration.apply(to: playerItem, metadata: .init(), resumeState: .init(position: at(resumePosition), id: id))
        #expect(playerItem.currentTime() == resumePosition)
    }

    @Test
    func applyToPlayerItemWithNonMatchingResumeState() {
        let startTime = CMTime(value: 7, timescale: 1)
        let configuration = PlaybackConfiguration(position: at(startTime))
        let playerItem = AVPlayerItem(url: Stream.onDemand.url).withId(UUID())
        configuration.apply(to: playerItem, metadata: .init(), resumeState: .init(position: at(.init(value: 14, timescale: 1)), id: UUID()))
        #expect(playerItem.currentTime() == startTime)
    }

    @Test
    func doesNotApplyToLoadingPlayerItemWithMatchingResumeState() {
        let startTime = CMTime(value: 7, timescale: 1)
        let configuration = PlaybackConfiguration(position: at(startTime))
        let id = UUID()
        let playerItem = Resource.loading().playerItem(with: .default).withId(id)
        configuration.apply(to: playerItem, metadata: .init(), resumeState: .init(position: at(.init(value: 14, timescale: 1)), id: id))
        #expect(playerItem.currentTime() == startTime)
    }

    @Test
    func doesNotApplyToFailedPlayerItemWithMatchingResumeState() {
        let startTime = CMTime(value: 7, timescale: 1)
        let configuration = PlaybackConfiguration(position: at(startTime))
        let id = UUID()
        let playerItem = Resource.failing(error: AnyError()).playerItem(with: .default).withId(id)
        configuration.apply(to: playerItem, metadata: .init(), resumeState: .init(position: at(.init(value: 14, timescale: 1)), id: id))
        #expect(playerItem.currentTime() == startTime)
    }

    @Test
    func applyToPlayerItemWithMatchingResumeStateInBlockedTimeRange() {
        let blockedTimeRangeEnd = CMTime(value: 17, timescale: 1)
        let configuration = PlaybackConfiguration(position: at(.init(value: 7, timescale: 1)))
        let id = UUID()
        let playerItem = AVPlayerItem(url: Stream.onDemand.url).withId(UUID())
        configuration.apply(
            to: playerItem,
            metadata: .init(timeRanges: [
                .init(kind: .blocked, start: .init(value: 2, timescale: 1), end: blockedTimeRangeEnd)
            ]),
            resumeState: .init(position: at(.init(value: 14, timescale: 1)), id: id)
        )
        #expect(playerItem.currentTime() == blockedTimeRangeEnd)
    }
}
