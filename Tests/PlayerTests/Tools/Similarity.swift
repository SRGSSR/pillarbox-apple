//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

@testable import PillarboxPlayer

import CoreMedia

infix operator ~~ : ComparisonPrecedence

/// Describes types which cannot conform to `Equatable` but still need to be meaningfully compared in tests.
protocol Similar {
    static func ~~ (lhs: Self, rhs: Self) -> Bool
}

extension Similar {
    func isSimilar(to other: Self) -> Bool {
        self ~~ other
    }
}

extension Array: Similar where Element: Similar {
    static func ~~ (lhs: Self, rhs: Self) -> Bool {
        guard lhs.count == rhs.count else { return false }
        return zip(lhs, rhs).allSatisfy(~~)
    }
}

extension Resource: Similar {
    static func ~~ (lhs: Resource, rhs: Resource) -> Bool {
        switch (lhs, rhs) {
        case let (.simple(url: lhsUrl), .simple(url: rhsUrl)),
            let (.custom(url: lhsUrl, delegate: _), .custom(url: rhsUrl, delegate: _)),
            let (.encrypted(url: lhsUrl, delegate: _), .encrypted(url: rhsUrl, delegate: _)):
            return lhsUrl == rhsUrl
        default:
            return false
        }
    }
}

extension NowPlaying.Info: Similar {
    static func ~~ (lhs: Self, rhs: Self) -> Bool {
        // swiftlint:disable:next legacy_objc_type
        NSDictionary(dictionary: lhs).isEqual(to: rhs)
    }
}

extension MetricEvent: Similar {
    static func ~~ (lhs: MetricEvent, rhs: MetricEvent) -> Bool {
        switch (lhs.kind, rhs.kind) {
        case (.metadata, .metadata), (.asset, .asset), (.failure, .failure), (.warning, .warning):
            return true
        default:
            return false
        }
    }
}

func beSimilar<T>() -> ((T, T) -> Bool) where T: Similar {
    { $0 ~~ $1 }
}

func beClose(within tolerance: TimeInterval) -> ((CMTime, CMTime) -> Bool) {
    CMTime.close(within: tolerance)
}

func beClose(within tolerance: TimeInterval) -> ((CMTimeRange, CMTimeRange) -> Bool) {
    CMTimeRange.close(within: tolerance)
}
