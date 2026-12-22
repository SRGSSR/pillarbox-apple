//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import PillarboxCore

// The system might call overridden methods from any thread. State is therefore protected with locks instead of being
// isolated to the main actor.
class QueuePlayer: AVQueuePlayer, @unchecked Sendable {
    nonisolated static let notificationCenter = NotificationCenter()

    nonisolated private let seekQueue = RecursiveLock(initialState: SeekQueue())
    nonisolated private let _blockedTimeRanges = RecursiveLock<[CMTimeRange]>(initialState: [])

    // Starting with iOS 17 accessing media selection criteria might be slow. Use a cache for the lifetime of the
    // player.
    nonisolated private let _mediaSelectionCriteria = RecursiveLock<[AVMediaCharacteristic: AVPlayerMediaSelectionCriteria?]>(initialState: [:])

    nonisolated var blockedTimeRanges: [CMTimeRange] {
        get {
            _blockedTimeRanges.locked()
        }
        set {
            _blockedTimeRanges.setLocked(newValue)
        }
    }

    nonisolated var mediaSelectionCriteria: [AVMediaCharacteristic: AVPlayerMediaSelectionCriteria?] {
        _mediaSelectionCriteria.locked()
    }

    nonisolated private var targetSeek: Seek? {
        seekQueue.withLock(\.target)
    }

    // Without a playable item the system immediately cancels seeks, which therefore must not be attempted again.
    nonisolated private var canPerformSeek: Bool {
        guard let currentItem else { return false }
        return currentItem.status != .failed
    }

    nonisolated var targetSeekTime: CMTime? {
        targetSeek?.position.time
    }

    override nonisolated func seek(to time: CMTime, toleranceBefore: CMTime, toleranceAfter: CMTime, completionHandler: @escaping @Sendable (Bool) -> Void) {
        seek(to: time, toleranceBefore: toleranceBefore, toleranceAfter: toleranceAfter, smooth: false, completionHandler: completionHandler)
    }

    nonisolated func seek(
        to time: CMTime,
        toleranceBefore: CMTime = .positiveInfinity,
        toleranceAfter: CMTime = .positiveInfinity,
        smooth: Bool,
        completionHandler: @escaping @Sendable (Bool) -> Void
    ) {
        assert(time.isValid)

        guard !items().isEmpty else {
            completionHandler(true)
            return
        }

        let seek = unblockedSeek(Seek(
            to(time, toleranceBefore: toleranceBefore, toleranceAfter: toleranceAfter),
            isSmooth: smooth,
            completionHandler: completionHandler
        ))

        notifySeekStart(at: seek.position.time)
        guard seekQueue.withLock({ $0.append(seek) }) else { return }

        enqueue(seek: seek) { [weak self] in
            guard let self else { return }
            notifySeekEnd()
        }
    }

    nonisolated func enqueue(seek: Seek, completion: @escaping @Sendable () -> Void) {
        seekQueue.withLock { $0.start() }
        self.seek(safelyTo: seek.position) { [weak self] finished in
            self?.process(seek: seek, finished: finished, completion: completion)
        }
    }

    nonisolated private func seek(safelyTo position: Position, completionHandler: @escaping @Sendable (Bool) -> Void) {
        let endTimeRange = CMTimeRange(start: timeRange.end - CMTime(value: 18, timescale: 1), end: timeRange.end)
        if duration.isIndefinite || !endTimeRange.containsTime(position.time) {
            super.seek(
                to: position.time,
                toleranceBefore: position.toleranceBefore,
                toleranceAfter: position.toleranceAfter,
                completionHandler: completionHandler
            )
        }
        else {
            super.seek(
                to: position.time,
                toleranceBefore: .zero,
                toleranceAfter: .zero,
                completionHandler: completionHandler
            )
        }
    }

    nonisolated private func process(seek: Seek, finished: Bool, completion: @escaping @Sendable () -> Void) {
        let (superseded, action) = seekQueue.withLock { $0.end(seek, finished: finished) }
        superseded.complete()
        switch action {
        case .wait:
            break
        case let .perform(seek) where canPerformSeek:
            enqueue(seek: seek, completion: completion)
        case .perform:
            let cancelledSeeks = seekQueue.withLock { $0.removeAll() }
            completion()
            cancelledSeeks.forEach { $0.completionHandler(false) }
        case let .complete(seek):
            completion()
            seek.completionHandler(true)
        }
    }

    override nonisolated func seek(to time: CMTime, completionHandler: @escaping @Sendable (Bool) -> Void) {
        seek(to: time, toleranceBefore: .positiveInfinity, toleranceAfter: .positiveInfinity, completionHandler: completionHandler)
    }

    override nonisolated func seek(to time: CMTime) {
        seek(to: time) { _ in }
    }

    nonisolated private func notifySeekStart(at time: CMTime) {
        Self.notificationCenter.post(name: .willSeek, object: self, userInfo: [SeekNotificationKey.time: time])
    }

    nonisolated private func notifySeekEnd() {
        Self.notificationCenter.post(name: .didSeek, object: self)
    }

    nonisolated private func unblockedSeek(_ seek: Seek) -> Seek {
        guard let allowedPosition = seek.position.after(blockedTimeRanges) else { return seek }
        return Seek(allowedPosition, isSmooth: false, completionHandler: seek.completionHandler)
    }

    override nonisolated func mediaSelectionCriteria(forMediaCharacteristic mediaCharacteristic: AVMediaCharacteristic) -> AVPlayerMediaSelectionCriteria? {
        if let cachedCriteria = mediaSelectionCriteria[mediaCharacteristic] {
            return cachedCriteria
        }
        else {
            let criteria = super.mediaSelectionCriteria(forMediaCharacteristic: mediaCharacteristic)
            _mediaSelectionCriteria.withLock { $0[mediaCharacteristic] = criteria }
            return criteria
        }
    }

    override nonisolated func setMediaSelectionCriteria(
        _ criteria: AVPlayerMediaSelectionCriteria?,
        forMediaCharacteristic mediaCharacteristic: AVMediaCharacteristic
    ) {
        _mediaSelectionCriteria.withLock { $0[mediaCharacteristic] = criteria }
        super.setMediaSelectionCriteria(criteria, forMediaCharacteristic: mediaCharacteristic)
        Self.notificationCenter.post(name: .didUpdateMediaSelectionCriteria, object: self, userInfo: [
            MediaSelectionCriteriaUpdateNotificationKey.mediaSelection: mediaSelectionCriteria
        ])
    }

    // Seeks in progress are not processed anymore once the player has been released.
    deinit {
        seekQueue.withLock { $0.removeAll() }.forEach { $0.completionHandler(false) }
    }
}
