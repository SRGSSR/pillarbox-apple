//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import CoreMedia

struct ItemProperties: Equatable, Sendable {
    static let empty = Self(
        item: nil,
        isLoaded: false,
        status: .unknown,
        duration: .invalid,
        minimumTimeOffsetFromLive: .invalid,
        presentationSize: nil,
        isStalled: false
    )

    let item: AVPlayerItem?
    let isLoaded: Bool
    let status: ItemStatus

    let duration: CMTime
    let minimumTimeOffsetFromLive: CMTime

    let presentationSize: CGSize?

    let isStalled: Bool
}

extension ItemProperties {
    func time() -> CMTime {
        item?.currentTime() ?? .invalid
    }

    func date() -> Date? {
        // Check cached duration validity first. This avoids potentially costly date retrieval when playing some
        // content (e.g., MP3).
        duration.isValid ? item?.currentDate() : nil
    }

    func metrics() -> Metrics? {
        guard let item, isLoaded, let state = MetricsState(from: item) else { return nil }
        return state.metrics(from: .empty)
    }
}
