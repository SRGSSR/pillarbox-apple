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
struct AVPlayerTests {
    @Test
    func timeRangeWhenEmpty() {
        let player = AVPlayer()
        #expect(player.timeRange == .invalid)
    }

    @Test
    func timeRangeForOnDemand() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        await expectEventually(player.timeRange, equals: CMTimeRange(start: .zero, duration: Stream.onDemand.duration))
    }

    @Test
    func durationWhenEmpty() {
        let player = AVPlayer()
        #expect(player.duration == .invalid)
    }

    @Test
    func durationForOnDemand() async {
        let item = AVPlayerItem(url: Stream.onDemand.url)
        let player = AVPlayer(playerItem: item)
        #expect(player.duration == .invalid)
        await expectEventually(player.duration, equals: Stream.onDemand.duration)
    }

    @Test
    func durationForLive() async {
        let item = AVPlayerItem(url: Stream.live.url)
        let player = AVPlayer(playerItem: item)
        #expect(player.duration == .invalid)
        await expectEventually(player.duration, equals: .indefinite)
    }

    @Test
    func durationForDvr() async {
        let item = AVPlayerItem(url: Stream.dvr.url)
        let player = AVPlayer(playerItem: item)
        #expect(player.duration == .invalid)
        await expectEventually(player.duration, equals: .indefinite)
    }
}
