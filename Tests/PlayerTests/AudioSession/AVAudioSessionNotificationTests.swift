//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import AVFAudio
import Combine
import Foundation
import Testing

@MainActor
@Suite(.requiresUpdateNotifications)
struct AVAudioSessionNotificationTests {
    init() throws {
        AVAudioSession.enableUpdateNotifications()
        try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, policy: .default, options: [])
    }

    private static func notifications(while executing: () throws -> Void) rethrows -> [Notification] {
        var notifications: [Notification] = []
        let cancellable = NotificationCenter.default.publisher(for: .didUpdateAudioSessionOptions)
            .sink { notifications.append($0) }
        defer {
            cancellable.cancel()
        }
        try executing()
        return notifications
    }

    @Test
    func updateWithSetCategoryModePolicyOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, mode: .default, policy: .default, options: [.duckOthers])
        }
        #expect(notifications == [
            Notification(name: .didUpdateAudioSessionOptions, object: audioSession)
        ])
    }

    @Test
    func noUpdateWithSetCategoryModePolicyOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, mode: .default, policy: .default, options: [])
        }
        #expect(notifications.isEmpty)
    }

    @Test
    func updateWithSetCategoryModeOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
        }
        #expect(notifications == [
            Notification(name: .didUpdateAudioSessionOptions, object: audioSession)
        ])
    }

    @Test
    func noUpdateWithSetCategoryModeOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, mode: .default, options: [])
        }
        #expect(notifications.isEmpty)
    }

    @Test
    func updateWithSetCategoryOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, options: [.duckOthers])
        }
        #expect(notifications == [
            Notification(name: .didUpdateAudioSessionOptions, object: audioSession)
        ])
    }

    @Test
    func noUpdateWithSetCategoryOptions() throws {
        let audioSession = AVAudioSession.sharedInstance()
        let notifications = try Self.notifications {
            try audioSession.setCategory(.playback, options: [])
        }
        #expect(notifications.isEmpty)
    }
}

private extension Trait where Self == ConditionTrait {
    static var requiresUpdateNotifications: Self {
        .disabled("Not needed on iOS/tvOS 18 and later.") {
            if #available(iOS 18, tvOS 18, *) { true } else { false }
        }
    }
}
