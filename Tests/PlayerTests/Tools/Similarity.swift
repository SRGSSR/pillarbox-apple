//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia

/// Describes types which cannot conform to `Equatable` but still need to be meaningfully compared in tests.
protocol Similar {
    func isSimilar(to other: Self) -> Bool
}

extension Array: Similar where Element: Similar {
    func isSimilar(to other: Self) -> Bool {
        guard count == other.count else { return false }
        return zip(self, other).allSatisfy { $0.isSimilar(to: $1) }
    }
}

extension Resource: Similar {
    func isSimilar(to other: Self) -> Bool {
        switch (self, other) {
        case let (.simple(url: url), .simple(url: otherUrl)),
            let (.custom(url: url, delegate: _), .custom(url: otherUrl, delegate: _)),
            let (.encrypted(url: url, delegate: _), .encrypted(url: otherUrl, delegate: _)):
            return url == otherUrl
        default:
            return false
        }
    }
}

extension NowPlaying.Info: Similar {
    func isSimilar(to other: Self) -> Bool {
        // swiftlint:disable:next legacy_objc_type
        NSDictionary(dictionary: self).isEqual(to: other)
    }
}

extension MetricEvent: Similar {
    func isSimilar(to other: MetricEvent) -> Bool {
        switch (kind, other.kind) {
        case (.metadata, .metadata), (.asset, .asset), (.failure, .failure), (.warning, .warning):
            return true
        default:
            return false
        }
    }
}

func beSimilar<T>() -> ((T, T) -> Bool) where T: Similar {
    { $0.isSimilar(to: $1) }
}

func beClose(within tolerance: TimeInterval) -> ((CMTime, CMTime) -> Bool) {
    CMTime.close(within: tolerance)
}

func beClose(within tolerance: TimeInterval) -> ((CMTimeRange, CMTimeRange) -> Bool) {
    CMTimeRange.close(within: tolerance)
}
