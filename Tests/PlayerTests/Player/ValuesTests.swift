//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import PillarboxStreams
import Testing

@MainActor
struct ValuesTests {
    @Test
    func currentValueFirst() async {
        let player = Player()
        for await playbackState in player.values(at: \.playbackState) {
            #expect(playbackState == .idle)
            break
        }
    }

    @Test
    func playbackStates() async {
        let player = Player(item: .simple(url: Stream.shortOnDemand.url))
        player.play()
        var playbackStates: [PlaybackState] = []
        for await playbackState in player.values(at: \.playbackState) {
            playbackStates.append(playbackState)
            if playbackState == .ended {
                break
            }
        }
        #expect(playbackStates == [.idle, .playing, .ended])
    }

    @Test
    func cancellation() async {
        let player = Player()
        let task = Task {
            for await _ in player.values(at: \.playbackState) {}
            return true
        }
        task.cancel()
        let ended = await task.value
        #expect(ended)
    }
}
