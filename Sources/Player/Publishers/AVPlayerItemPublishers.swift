//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import Combine
import MediaAccessibility
import PillarboxCore

nonisolated extension AVPlayerItem {
    @MainActor
    func propertiesPublisher() -> AnyPublisher<PlayerItemProperties, Never> {
        Publishers.CombineLatest7(
            statusPublisher(),
            publisher(for: \.presentationSize),
            mediaSelectionPropertiesPublisher(),
            timePropertiesPublisher(),
            publisher(for: \.duration),
            minimumTimeOffsetFromLivePublisher(),
            isStalledPublisher()
        )
        .map { @Sendable [weak self, isLoaded] status, presentationSize, mediaSelectionProperties, timeProperties, duration, minimumTimeOffset, isStalled in
            let isKnown = (status != .unknown)
            return .init(
                itemProperties: .init(
                    item: self,
                    isLoaded: isLoaded,
                    status: status,
                    duration: isKnown ? duration : .invalid,
                    minimumTimeOffsetFromLive: minimumTimeOffset,
                    presentationSize: isKnown ? presentationSize : nil,
                    isStalled: isStalled
                ),
                mediaSelectionProperties: mediaSelectionProperties,
                timeProperties: isKnown ? timeProperties : .empty
            )
        }
        .removeDuplicates()
        .eraseToAnyPublisher()
    }

    private func timePropertiesPublisher() -> AnyPublisher<TimeProperties, Never> {
        Publishers.CombineLatest3(
            publisher(for: \.loadedTimeRanges),
            publisher(for: \.seekableTimeRanges),
            publisher(for: \.isPlaybackLikelyToKeepUp)
        )
        .map { .init(loadedTimeRanges: $0, seekableTimeRanges: $1, isPlaybackLikelyToKeepUp: $2) }
        .removeDuplicates()
        .eraseToAnyPublisher()
    }

    @MainActor
    private func mediaSelectionPropertiesPublisher() -> AnyPublisher<MediaSelectionProperties, Never> {
        // Placeholder properties never load. Requests would needlessly block threads until the placeholder is released.
        guard let urlAsset, !isLoading else { return Just(.empty).eraseToAnyPublisher() }
        return Publishers.CombineLatest3(
            urlAsset.mediaSelectionProviderPublisher(),
            mediaSelectionPublisher(),
            mediaAccessibilityCaptionAppearanceSettingsChangeDatePublisher()
        )
        .map { @Sendable provider, selection, settingsChangeDate in
            MediaSelectionProperties(provider: provider, selection: selection, settingsChangeDate: settingsChangeDate)
        }
        .prepend(.empty)
        .removeDuplicates()
        .eraseToAnyPublisher()
    }

    private func mediaSelectionPublisher() -> AnyPublisher<AVMediaSelection, Never> {
        publisher(for: \.status)
            .weakCapture(self)
            .compactMap { status, item -> AnyPublisher<AVMediaSelection, Never>? in
                guard status == .readyToPlay else { return nil }
                return item.publisher(for: \.currentMediaSelection)
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .prepend(currentMediaSelection)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    private func mediaAccessibilityCaptionAppearanceSettingsChangeDatePublisher() -> AnyPublisher<Date, Never> {
        NotificationCenter.default.publisher(for: kMACaptionAppearanceSettingsChangedNotification as Notification.Name)
            .map { _ in .now }
            .prepend(.now)
            .eraseToAnyPublisher()
    }

    @MainActor
    private func minimumTimeOffsetFromLivePublisher() -> AnyPublisher<CMTime, Never> {
        // Placeholder properties never load. Requests would needlessly block threads until the placeholder is released.
        guard let urlAsset, !isLoading else { return Just(.invalid).eraseToAnyPublisher() }
        return urlAsset.propertyPublisher(.minimumTimeOffsetFromLive)
            .replaceError(with: .invalid)
            .prepend(.invalid)
            .eraseToAnyPublisher()
    }
}

nonisolated extension AVPlayerItem {
    func statusPublisher() -> AnyPublisher<ItemStatus, Never> {
        Publishers.CombineLatest(
            publisher(for: \.status),
            isEndedPublisher()
        )
        .map { status, isEnded -> ItemStatus in
            switch status {
            case .readyToPlay:
                return isEnded ? .ended : .readyToPlay
            default:
                return .unknown
            }
        }
        .removeDuplicates()
        .eraseToAnyPublisher()
    }

    private func isEndedPublisher() -> AnyPublisher<Bool, Never> {
        Publishers.Merge(endTimeNotificationPublisher(), timeJumpedNotificationPublisher())
            .prepend(false)
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    private func endTimeNotificationPublisher() -> AnyPublisher<Bool, Never> {
        NotificationCenter.default.weakPublisher(for: Self.didPlayToEndTimeNotification, object: self)
            .map { _ in true }
            .eraseToAnyPublisher()
    }

    private func timeJumpedNotificationPublisher() -> AnyPublisher<Bool, Never> {
        NotificationCenter.default.weakPublisher(for: Self.timeJumpedNotification, object: self)
            .map { _ in false }
            .eraseToAnyPublisher()
    }
}

nonisolated extension AVPlayerItem {
    func isStalledPublisher() -> AnyPublisher<Bool, Never> {
        Publishers.Merge(
            NotificationCenter.default.weakPublisher(for: Self.playbackStalledNotification, object: self)
                .map { _ in true },
            publisher(for: \.isPlaybackLikelyToKeepUp)
                .compactMap { $0 ? false : nil }
        )
        .prepend(false)
        .removeDuplicates()
        .eraseToAnyPublisher()
    }
}

nonisolated extension AVPlayerItem {
    func errorPublisher() -> AnyPublisher<Error, Never> {
        Publishers.Merge(
            intrinsicErrorPublisher(),
            playbackErrorPublisher()
        )
        .eraseToAnyPublisher()
    }

    private func intrinsicErrorPublisher() -> AnyPublisher<Error, Never> {
        publisher(for: \.status)
            .filter { $0 == .failed }
            .weakCapture(self)
            .map { _, item in
                ItemError.error(for: item) ?? PlaybackError.unknown
            }
            .eraseToAnyPublisher()
    }

    private func playbackErrorPublisher() -> AnyPublisher<Error, Never> {
        NotificationCenter.default.weakPublisher(for: Self.failedToPlayToEndTimeNotification, object: self)
            .compactMap { $0.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey] as? Error }
            .eraseToAnyPublisher()
    }
}

nonisolated extension AVPlayerItem {
    func metricEventPublisher() -> AnyPublisher<MetricEvent, Never> {
        Publishers.Merge4(
            assetMetricEventPublisher(),
            failureMetricEventPublisher(),
            warningMetricEventPublisher(),
            stallEventPublisher()
        )
        .eraseToAnyPublisher()
    }

    func assetMetricEventPublisher() -> AnyPublisher<MetricEvent, Never> {
        publisher(for: \.isPlaybackLikelyToKeepUp)
            .first(where: \.self)
            .measureInterval(clock: .suspending)
            .weakCapture(self)
            .map { interval, item in
                MetricEvent(
                    kind: .asset(experience: interval.duration),
                    time: item.currentTime()
                )
            }
            .eraseToAnyPublisher()
    }

    func failureMetricEventPublisher() -> AnyPublisher<MetricEvent, Never> {
        errorPublisher()
            .first()
            .weakCapture(self)
            .map { error, item in
                MetricEvent(
                    kind: .failure(error),
                    time: item.currentTime()
                )
            }
            .eraseToAnyPublisher()
    }

    func warningMetricEventPublisher() -> AnyPublisher<MetricEvent, Never> {
        NotificationCenter.default.weakPublisher(for: Self.newErrorLogEntryNotification, object: self)
            .compactMap { notification -> Error? in
                guard let lastErrorEvent = (notification.object as? AVPlayerItem)?.errorLog()?.events.last else { return nil }
                return NSError(
                    domain: lastErrorEvent.errorDomain,
                    code: lastErrorEvent.errorStatusCode,
                    userInfo: [
                        NSLocalizedDescriptionKey: lastErrorEvent.errorComment
                    ].compactMapValues { $0 }
                )
            }
            .weakCapture(self)
            .map { error, item in
                MetricEvent(
                    kind: .warning(error),
                    time: item.currentTime()
                )
            }
            .eraseToAnyPublisher()
    }

    func stallEventPublisher() -> AnyPublisher<MetricEvent, Never> {
        isStalledPublisher()
            .dropFirst()
            .removeDuplicates()
            .weakCapture(self)
            .map { isStalled, item in
                MetricEvent(
                    kind: isStalled ? .stall : .resumeAfterStall,
                    time: item.currentTime()
                )
            }
            .eraseToAnyPublisher()
    }
}
