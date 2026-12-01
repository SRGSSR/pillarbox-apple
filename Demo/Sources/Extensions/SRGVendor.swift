//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation
import SRGDataProviderModel

extension SRGVendor {
    var name: String {
        switch self {
        case .SRF:
            return "SRF"
        case .RTS:
            return "RTS"
        case .RSI:
            return "RSI"
        case .RTR:
            return "RTR"
        case .SWI:
            return "SWI"
        default:
            return "-"
        }
    }
}

extension SRGVendor: @retroactive CustomLocalizedStringResourceConvertible {
    // swiftlint:disable:next missing_docs
    public var localizedStringResource: LocalizedStringResource {
        .init(stringLiteral: name)
    }
}
