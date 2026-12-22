//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation
import PillarboxPlayer

extension MediaSelectionOption {
    var languageIdentifier: String? {
        switch self {
        case let .on(option):
            return option.languageIdentifier
        default:
            return nil
        }
    }
}

extension AVMediaSelectionOption {
    var languageIdentifier: String? {
        locale?.identifier
    }
}
