//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import ObjectiveC
import PillarboxExpectations
import PillarboxStreams
import Testing
import UIKit

#if os(iOS)
@MainActor
struct VisibilityTrackerTests {
    @Test
    func initiallyVisible() {
        let visibilityTracker = VisibilityTracker()
        #expect(!visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func initiallyHidden() {
        let visibilityTracker = VisibilityTracker(isUserInterfaceHidden: true)
        #expect(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func noToggleWithoutPlayer() {
        let visibilityTracker = VisibilityTracker()
        visibilityTracker.toggle()
        #expect(!visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func toggle() {
        let visibilityTracker = VisibilityTracker()
        visibilityTracker.player = Player()
        visibilityTracker.toggle()
        #expect(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func initiallyVisibleIfPaused() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5, isUserInterfaceHidden: true)
        visibilityTracker.player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        await expectEventually(!visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func visibleWhenPaused() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5, isUserInterfaceHidden: true)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        visibilityTracker.player = player
        player.play()
        await expectEventually(player.playbackState, equals: .playing)
        #expect(visibilityTracker.isUserInterfaceHidden)
        player.pause()
        await expectEventually(!visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func noAutoHideWhileIdle() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        visibilityTracker.player = Player()
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func autoHideWhilePlaying() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        player.play()
        visibilityTracker.player = player
        await expectEventually(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func noAutoHideWhilePaused() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        visibilityTracker.player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func noAutoHideWhileEnded() async {
        let visibilityTracker = VisibilityTracker(delay: Stream.shortOnDemand.duration.seconds + 0.5)
        let player = Player(item: PlayerItem.simple(url: Stream.shortOnDemand.url))
        player.play()
        visibilityTracker.player = player
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func noAutoHideWhileFailed() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        visibilityTracker.player = Player(item: PlayerItem.simple(url: Stream.unavailable.url))
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func noAutoHideWithEmptyPlayer() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        visibilityTracker.player = Player()
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func noAutoHideWithoutPlayer() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .seconds(1))
    }

    @Test
    func resetAutoHide() async {
        let visibilityTracker = VisibilityTracker(delay: 0.3)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        visibilityTracker.player = player
        player.play()
        await expectEventually(player.playbackState, equals: .playing)
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .milliseconds(200))
        visibilityTracker.reset()
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .milliseconds(200))
    }

    @Test
    func resetDoesNotShowControls() {
        let visibilityTracker = VisibilityTracker(isUserInterfaceHidden: true)
        visibilityTracker.reset()
        #expect(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func autoHideAfterUnhide() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5, isUserInterfaceHidden: true)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        player.play()
        visibilityTracker.player = player
        visibilityTracker.toggle()
        await expectEventually(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func autoHideAfterVoiceOverStatusChangeInBackground() async {
        let visibilityTracker = VisibilityTracker(delay: 0.5)
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        visibilityTracker.player = player
        player.play()
        await expectEventually(player.playbackState, equals: .playing)
        DispatchQueue.global().async {
            NotificationCenter.default.post(name: UIAccessibility.voiceOverStatusDidChangeNotification, object: nil)
        }
        await expectEventually(visibilityTracker.isUserInterfaceHidden)
    }

    @Test(.requiresCrashSupport)
    func invalidDelay() {
        expectCrash {
            _ = VisibilityTracker(delay: -5)
        }
    }

    @Test
    func playerChangeDoesNotHideUserInterface() {
        let visibilityTracker = VisibilityTracker()
        visibilityTracker.player = Player()
        #expect(!visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func playerChangeDoesNotShowUserInterface() {
        let visibilityTracker = VisibilityTracker(isUserInterfaceHidden: true)
        visibilityTracker.player = Player()
        #expect(visibilityTracker.isUserInterfaceHidden)
    }

    @Test
    func playerChangeResetsAutoHide() async {
        let player1 = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        player1.play()
        await expectEventually(player1.playbackState, equals: .playing)

        let player2 = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        player2.play()
        await expectEventually(player2.playbackState, equals: .playing)

        let visibilityTracker = VisibilityTracker(delay: 0.5)
        visibilityTracker.player = player1
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .milliseconds(400))

        visibilityTracker.player = player2
        await expectAlways(!visibilityTracker.isUserInterfaceHidden, during: .milliseconds(400))
    }

    @Test
    func deallocation() {
        var visibilityTracker: VisibilityTracker? = .init()
        weak let weakVisibilityTracker = visibilityTracker
        autoreleasepool {
            visibilityTracker = nil
        }
        #expect(weakVisibilityTracker == nil)
    }

    @Test
    func deallocationWhilePlaying() async {
        var visibilityTracker: VisibilityTracker? = .init()
        let player = Player(item: PlayerItem.simple(url: Stream.onDemand.url))
        player.play()
        visibilityTracker?.player = player
        await expectEventually(player.playbackState, equals: .playing)

        weak let weakVisibilityTracker = visibilityTracker
        autoreleasepool {
            visibilityTracker = nil
        }
        #expect(weakVisibilityTracker == nil)
    }
}
#endif
