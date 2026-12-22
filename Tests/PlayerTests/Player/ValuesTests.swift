//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import Nimble
import PillarboxStreams

@MainActor
final class ValuesTests: TestCase {
    func testCurrentValueFirst() async {
        let player = Player()
        for await playbackState in player.values(at: \.playbackState) {
            expect(playbackState).to(equal(.idle))
            break
        }
    }

    func testPlaybackStates() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.play()
        var playbackStates: [PlaybackState] = []
        for await playbackState in player.values(at: \.playbackState) {
            playbackStates.append(playbackState)
            if playbackState == .ended {
                break
            }
        }
        expect(playbackStates).to(equal([.idle, .playing, .ended]))
    }

    func testCancellation() async {
        let player = Player()
        let task = Task {
            for await _ in player.values(at: \.playbackState) {}
            return true
        }
        task.cancel()
        let ended = await task.value
        expect(ended).to(beTrue())
    }
}
