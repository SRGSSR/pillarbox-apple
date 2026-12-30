//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import DequeModule
import PillarboxCore

// FIXME: Pending seeks are not always handled correctly:
//   - Removing all items while several smooth seeks are pending crashes, as the canceled seek is endlessly attempted again.
//   - A smooth seek started from the completion handler of another one never calls its own completion handler.
//   - Some completion handlers are never called if the player is released while seeks are pending.

// The system might call overridden methods from any thread. State is therefore protected with locks instead of being
// isolated to the main actor.
class QueuePlayer: AVQueuePlayer, @unchecked Sendable {
    nonisolated static let notificationCenter = NotificationCenter()

    nonisolated private let pendingSeeks = RecursiveLock<Deque<Seek>>(initialState: [])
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
        pendingSeeks.withLock(\.last)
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
        let count = pendingSeeks.withLock { pendingSeeks in
            pendingSeeks.append(seek)
            return pendingSeeks.count
        }

        if seek.isSmooth && count != 1 {
            return
        }

        enqueue(seek: seek) { [weak self] in
            guard let self else { return }
            notifySeekEnd()
        }
    }

    nonisolated func enqueue(seek: Seek, completion: @escaping @Sendable () -> Void) {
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
        if let targetSeek, seek != targetSeek {
            while let pendingSeek = popPendingSeek(before: targetSeek) {
                pendingSeek.completionHandler(targetSeek.isSmooth)
            }
            if finished {
                enqueue(seek: targetSeek, completion: completion)
            }
        }
        else if finished {
            completion()
            seek.completionHandler(finished)
            pendingSeeks.setLocked([])
        }
        else {
            enqueue(seek: seek, completion: completion)
        }
    }

    nonisolated private func popPendingSeek(before targetSeek: Seek) -> Seek? {
        pendingSeeks.withLock { pendingSeeks in
            guard let pendingSeek = pendingSeeks.first, pendingSeek != targetSeek else { return nil }
            return pendingSeeks.removeFirst()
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
}
