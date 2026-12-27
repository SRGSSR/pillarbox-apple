//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFAudio
import Combine
import Foundation
import PillarboxExpectations
import Testing

@MainActor
@Suite(.requiresUpdateNotifications)
struct AVAudioSessionNotificationTests {
    init() throws {
        AVAudioSession.enableUpdateNotifications()
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, policy: .default, options: [])
    }

    @Test
    func updateWithSetCategoryModePolicyOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectEqualPublished(
            values: [
                Notification(name: .didUpdateAudioSessionOptions, object: audioSession),
            ],
            from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions),
            during: .zero
        ) {
            try audioSession.setCategory(.playback, mode: .default, policy: .default, options: [.duckOthers])
        }
    }

    @Test
    func noUpdateWithSetCategoryModePolicyOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectNothingPublished(from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions), during: .zero) {
            try audioSession.setCategory(.playback, mode: .default, policy: .default, options: [])
        }
    }

    @Test
    func updateWithSetCategoryModeOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectEqualPublished(
            values: [
                Notification(name: .didUpdateAudioSessionOptions, object: audioSession),
            ],
            from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions),
            during: .zero
        ) {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
        }
    }

    @Test
    func noUpdateWithSetCategoryModeOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectNothingPublished(from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions), during: .zero) {
            try audioSession.setCategory(.playback, mode: .default, options: [])
        }
    }

    @Test
    func updateWithSetCategoryOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectEqualPublished(
            values: [
                Notification(name: .didUpdateAudioSessionOptions, object: audioSession),
            ],
            from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions),
            during: .zero
        ) {
            try audioSession.setCategory(.playback, options: [.duckOthers])
        }
    }

    @Test
    func noUpdateWithSetCategoryOptions() async throws {
        let audioSession = AVAudioSession.sharedInstance()
        try await expectNothingPublished(from: NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions), during: .zero) {
            try audioSession.setCategory(.playback, options: [])
        }
    }
}

private extension Trait where Self == ConditionTrait {
    static var requiresUpdateNotifications: Self {
        .disabled("Not needed on iOS/tvOS 18 and later.") {
            if #available(iOS 18, tvOS 18, *) { true } else { false }
        }
    }
}
