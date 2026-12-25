//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import UIKit

enum PlaybackHudFontSize: CaseIterable, CustomLocalizedStringResourceConvertible {
    case small
    case `default`
    case large

    private static let smallValue = constant(iOS: 9, tvOS: 30)
    private static let defaultValue = constant(iOS: 18, tvOS: 40)
    private static let largeValue = constant(iOS: 27, tvOS: 50)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .small:
            return "Small"
        case .default:
            return "Default"
        case .large:
            return "Large"
        }
    }

    private static func value(from size: Self) -> Int {
        switch size {
        case .small:
            return smallValue
        case .default:
            return defaultValue
        case .large:
            return largeValue
        }
    }

    private static func size(fromValue value: Int) -> Self {
        switch value {
        case smallValue:
            return .small
        case largeValue:
            return .large
        default:
            return .default
        }
    }
}

// Raw values depend on the screen scale, which is only available on the main actor.
extension PlaybackHudFontSize: @MainActor RawRepresentable {
    @MainActor var rawValue: Int {
        let value = Self.value(from: self)
        return Self.scaledValue(fromValue: value)
    }

    @MainActor
    init?(rawValue: Int) {
        let value = Self.value(fromScaledValue: rawValue)
        self = Self.size(fromValue: value)
    }

    @MainActor
    private static func scaledValue(fromValue value: Int) -> Int {
#if targetEnvironment(simulator)
        value
#else
        value * Int(UIScreen.main.scale)
#endif
    }

    @MainActor
    private static func value(fromScaledValue value: Int) -> Int {
#if targetEnvironment(simulator)
        value
#else
        value / Int(UIScreen.main.scale)
#endif
    }
}
