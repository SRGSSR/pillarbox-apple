//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import AVFoundation

extension AVMetadataItem {
    convenience init?<T>(identifier: AVMetadataIdentifier, value: T?) where T: Sendable {
        guard let itemValue = value as? NSCopying & NSObjectProtocol else { return nil }
        let item = AVMutableMetadataItem()
        item.identifier = identifier
        item.extendedLanguageTag = "und"
        item.value = itemValue
        // Safe since the original value is sendable.
        nonisolated(unsafe) let responseValue = itemValue
        self.init(propertiesOf: item) { $0.respond(value: responseValue) }
    }
}
