//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation
import PillarboxPlayer
import SRGDataProviderModel

// Extensions allowing the use of KVO to detect user default changes by key.
// Keys and dynamic property names must match.
//
// For more information see https://stackoverflow.com/a/47856467/760435
extension UserDefaults {
    enum DemoSettingKey: String, CaseIterable {
        case presenterModeEnabled
        case smartNavigationEnabled
        case seekBehaviorSetting
        case routePickerSetting
        case backwardSkipInterval
        case forwardSkipInterval
        case vendor
        case serverSetting
        case qualitySetting
#if os(iOS)
        case downloadQualitySetting
        case downloadAudibleMediaSelectionSetting
        case downloadLegibleMediaSelectionSetting
#endif
    }

    @objc dynamic var presenterModeEnabled: Bool {
        bool(forKey: DemoSettingKey.presenterModeEnabled.rawValue)
    }

    @objc dynamic var smartNavigationEnabled: Bool {
        bool(forKey: DemoSettingKey.smartNavigationEnabled.rawValue)
    }

    var seekBehavior: SeekBehavior {
        switch seekBehaviorSetting {
        case .optimal:
            return .optimal
        case .deferred:
            return .deferred
        }
    }

#if os(iOS)
    var downloadConfiguration: DownloadConfiguration {
        var configuration = DownloadConfiguration(preferredPeakBitRate: downloadQualitySetting.preferredPeakBitRate)
        configuration.setMediaSelectionPreference(downloadAudibleMediaSelectionSetting.mediaSelectionPreference, for: .audible)
        configuration.setMediaSelectionPreference(downloadLegibleMediaSelectionSetting.mediaSelectionPreference, for: .legible)
        return configuration
    }
#endif

    @objc dynamic var seekBehaviorSetting: SeekBehaviorSetting {
        .init(rawValue: integer(forKey: DemoSettingKey.seekBehaviorSetting.rawValue)) ?? .optimal
    }

    @objc dynamic var routePickerSetting: RoutePickerSetting {
        .init(rawValue: integer(forKey: DemoSettingKey.routePickerSetting.rawValue)) ?? .button
    }

    @objc dynamic var backwardSkipInterval: TimeInterval {
        double(forKey: DemoSettingKey.backwardSkipInterval.rawValue)
    }

    @objc dynamic var forwardSkipInterval: TimeInterval {
        double(forKey: DemoSettingKey.forwardSkipInterval.rawValue)
    }

    @objc dynamic var vendor: SRGVendor {
        .init(rawValue: integer(forKey: DemoSettingKey.vendor.rawValue)) ?? .RTS
    }

    @objc dynamic var serverSetting: ServerSetting {
        .init(rawValue: integer(forKey: DemoSettingKey.serverSetting.rawValue)) ?? .production
    }

    @objc dynamic var qualitySetting: QualitySetting {
        .init(rawValue: integer(forKey: DemoSettingKey.qualitySetting.rawValue)) ?? .high
    }

#if os(iOS)
    @objc dynamic var downloadQualitySetting: QualitySetting {
        .init(rawValue: integer(forKey: DemoSettingKey.downloadQualitySetting.rawValue)) ?? .high
    }

    @objc dynamic var downloadAudibleMediaSelectionSetting: DownloadMediaSelectionSetting {
        .init(rawValue: integer(forKey: DemoSettingKey.downloadAudibleMediaSelectionSetting.rawValue)) ?? .automatic
    }

    @objc dynamic var downloadLegibleMediaSelectionSetting: DownloadMediaSelectionSetting {
        .init(rawValue: integer(forKey: DemoSettingKey.downloadLegibleMediaSelectionSetting.rawValue)) ?? .automatic
    }
#endif

    private static func registerDefaultDemoSettings() {
        standard.register(defaults: [
            DemoSettingKey.presenterModeEnabled.rawValue: false,
            DemoSettingKey.smartNavigationEnabled.rawValue: true,
            DemoSettingKey.seekBehaviorSetting.rawValue: SeekBehaviorSetting.optimal.rawValue,
            DemoSettingKey.routePickerSetting.rawValue: RoutePickerSetting.button.rawValue,
            DemoSettingKey.backwardSkipInterval.rawValue: 10,
            DemoSettingKey.forwardSkipInterval.rawValue: 10,
            DemoSettingKey.vendor.rawValue: SRGVendor.RTS.rawValue,
            DemoSettingKey.serverSetting.rawValue: ServerSetting.production.rawValue,
            DemoSettingKey.qualitySetting.rawValue: QualitySetting.high.rawValue,
        ])
    }

    func limitsPublisher() -> AnyPublisher<PlayerLimits, Never> {
        publisher(for: \.qualitySetting)
            .map(\.limits)
            .eraseToAnyPublisher()
    }
}

extension UserDefaults {
    enum PlaybackHudSettingKey: String, CaseIterable {
        case enabled = "enable"                 // Bool
        case color                              // Int, see `PlaybackHudColor`.
        case fontSize = "fontsize"              // Int >= 8
        case xOffset = "xoffset"                // Int >= 1
        case yOffset = "yoffset"                // Int >= 1
    }

    // User defaults are thread-safe but not marked as `Sendable`.
    nonisolated(unsafe) static let playbackHud = UserDefaults(suiteName: "com.apple.avfoundation.videoperformancehud")

    static let playbackHudDefaultHudXOffset = 20
    static let playbackHudDefaultHudYOffset = 20

    static func resetPlaybackHudSettings() {
        guard let playbackHud else { return }
        PlaybackHudSettingKey.allCases.forEach { key in
            playbackHud.removeObject(forKey: key.rawValue)
        }
    }

    @MainActor
    private static func registerDefaultPlaybackHudSettings() {
        playbackHud?.register(defaults: [
            PlaybackHudSettingKey.fontSize.rawValue: PlaybackHudFontSize.default.rawValue,
            PlaybackHudSettingKey.xOffset.rawValue: Self.playbackHudDefaultHudXOffset,
            PlaybackHudSettingKey.yOffset.rawValue: Self.playbackHudDefaultHudYOffset,
        ])
    }
}

extension UserDefaults {
    @MainActor
    static func registerDefaults() {
        registerDefaultDemoSettings()
        registerDefaultPlaybackHudSettings()
    }
}
