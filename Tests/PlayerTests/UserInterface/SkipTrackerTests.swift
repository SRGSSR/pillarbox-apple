//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxExpectations
import PillarboxStreams
import Testing

#if os(iOS)
@MainActor
struct SkipTrackerTests {
    @Test
    func requestsWithEmptyPlayer() {
        let skipTracker = SkipTracker()
        #expect(!skipTracker.requestSkip(.forward))
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .inactive)
    }

    @Test
    func fulfilledRequest() async {
        let skipTracker = SkipTracker()
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.requestSkip(.backward))
    }

    @Test
    func unfulfilledRequest() async {
        let skipTracker = SkipTracker()
        let player = Player(item: PlayerItem.simple(url: Stream.live.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        #expect(!skipTracker.requestSkip(.backward))
    }

    @Test
    func identicalRequests() async {
        let skipTracker = SkipTracker()
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .inactive)
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(10))
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(20))
    }

    @Test
    func mixedRequests() async {
        let skipTracker = SkipTracker()
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .inactive)
        #expect(!skipTracker.requestSkip(.forward))
        #expect(skipTracker.state == .inactive)
        #expect(skipTracker.requestSkip(.forward))
        #expect(skipTracker.state == .skippingForward(10))
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(10))
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(20))
    }

    @Test
    func spacedRequests() async {
        let skipTracker = SkipTracker(delay: 0.1)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        try? await Task.sleep(for: .milliseconds(200))
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .inactive)
    }

    @Test
    func resetAfterDelay() async {
        let skipTracker = SkipTracker(delay: 0.1)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(10))
        try? await Task.sleep(for: .milliseconds(200))
        #expect(skipTracker.state == .inactive)
    }

    @Test
    func playerPosition() async {
        let skipTracker = SkipTracker()
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        skipTracker.player = player
        await expectEventually(player.playbackState, equals: .paused)
        #expect(!skipTracker.requestSkip(.forward))
        #expect(skipTracker.requestSkip(.forward))
        await expectEventually(player.time().seconds > 5)
    }

    @Test(.requiresCrashSupport)
    func invalidDelay() {
        expectCrash {
            _ = SkipTracker(delay: 0)
        }
    }

    @Test(.requiresCrashSupport)
    func invalidCount() {
        expectCrash {
            _ = SkipTracker(count: 0)
        }
    }

    @Test
    func playerChangeResetsTracking() async {
        let player1 = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        await expectEventually(player1.playbackState, equals: .paused)

        let player2 = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        await expectEventually(player2.playbackState, equals: .paused)

        let skipTracker = SkipTracker()
        skipTracker.player = player1
        #expect(!skipTracker.requestSkip(.backward))
        #expect(skipTracker.requestSkip(.backward))
        #expect(skipTracker.state == .skippingBackward(10))

        skipTracker.player = player2
        #expect(skipTracker.state == .inactive)
    }
}
#endif
