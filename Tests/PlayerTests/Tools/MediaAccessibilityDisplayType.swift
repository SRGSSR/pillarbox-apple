//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import MediaAccessibility

enum MediaAccessibilityDisplayType {
    case automatic
    case forcedOnly
    case alwaysOn(languageCode: String)

    /// Applies the setting system-wide.
    ///
    /// The setting persists between test runs but AVFoundation only considers it once it has changed in the current
    /// process. Another value is therefore always applied first.
    func apply() {
        switch self {
        case .automatic:
            MACaptionAppearanceSetDisplayType(.user, .forcedOnly)
            MACaptionAppearanceSetDisplayType(.user, .automatic)
        case .forcedOnly:
            MACaptionAppearanceSetDisplayType(.user, .automatic)
            MACaptionAppearanceSetDisplayType(.user, .forcedOnly)
        case let .alwaysOn(languageCode: languageCode):
            MACaptionAppearanceSetDisplayType(.user, .automatic)
            MACaptionAppearanceSetDisplayType(.user, .alwaysOn)
            MACaptionAppearanceAddSelectedLanguage(.user, languageCode as CFString)
        }
    }
}
