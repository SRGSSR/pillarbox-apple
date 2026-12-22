//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import PillarboxPlayer
import SwiftUI

private struct HighSpeedCapsule: View {
    let speed: Float

    var body: some View {
        Text("\(speed, specifier: "%g×") \(Image(systemName: "forward.fill"))")
            .font(.footnote)
            .bold()
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(.white)
            .background(.black.opacity(0.7))
            .clipShape(.capsule)
    }
}

// swiftlint:disable:next file_types_order
private struct HighSpeedGestureView<Content>: View where Content: View {
    @GestureState private var isLongPressing = false
    @State private var timer: Timer?

    let content: () -> Content
    let action: @MainActor (_ finished: Bool) -> Void

    var body: some View {
        content()
            .simultaneousGesture(longPressGesture())
            .onChange(of: isLongPressing) { isPressing in
                timer?.invalidate()
                if !isPressing {
                    action(true)
                }
                else {
                    timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: false) { [action] _ in
                        MainActor.assumeIsolated { action(false) }
                    }
                }
            }
    }

    private func longPressGesture() -> some Gesture {
        LongPressGesture(minimumDuration: .infinity, maximumDistance: .infinity)
            .updating($isLongPressing) { value, state, _ in
                state = value
            }
    }
}

private struct HighSpeedView<Content>: View where Content: View {
    private let highSpeed: Float = 2
    @State private var speed: Float?

    private var displaysCapsule: Bool {
        speed != nil && speed != highSpeed && player.playbackSpeedRange.contains(highSpeed) && player.playbackState == .playing
    }

    @ObservedObject var player: Player
    let content: () -> Content

    var body: some View {
        HighSpeedGestureView(content: content) { finished in
            if !finished {
                speed = player.playbackSpeed
                player.playbackSpeed = highSpeed
            }
            else if let speed {
                player.playbackSpeed = speed
                self.speed = nil
            }
        }
        .overlay(alignment: .top) {
            HighSpeedCapsule(speed: highSpeed)
                .opacity(displaysCapsule ? 1 : 0)
                .animation(.easeInOut(duration: 0.1), value: displaysCapsule)
                .padding()
        }
    }
}

extension View {
    @ContentBuilder
    func supportsHighSpeed(_ supported: Bool = true, for player: Player) -> some View {
        if supported {
            HighSpeedView(player: player) {
                self
            }
        }
        else {
            self
        }
    }
}

#Preview {
    HighSpeedCapsule(speed: 2)
}
