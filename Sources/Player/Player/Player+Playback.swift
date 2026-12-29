//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

public extension Player {
    /// A Boolean describing whether the player should play content when possible.
    nonisolated var shouldPlay: Bool {
        get {
            queuePlayer.rate != 0
        }
        set {
            if newValue {
                queuePlayer.rate = queuePlayer.defaultRate
            }
            else {
                queuePlayer.rate = 0
            }
        }
    }

    /// Resumes playback.
    nonisolated func play() {
        shouldPlay = true
    }

    /// Pauses playback.
    nonisolated func pause() {
        shouldPlay = false
    }

    /// Toggles playback between play and pause.
    nonisolated func togglePlayPause() {
        shouldPlay.toggle()
    }
}
