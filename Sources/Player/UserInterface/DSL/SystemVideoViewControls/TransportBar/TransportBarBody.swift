//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import UIKit

/// A body for elements not supporting wrapping in a transport bar.
public struct TransportBarBodyNotSupported: TransportBarBody {
    @MainActor
    public func toMenuElement() -> UIMenuElement? {
        // swiftlint:disable:previous missing_docs unavailable_function
        // swiftlint:disable:next fatal_error_message
        fatalError()
    }
}

/// A protocol describing the body of elements wrapped in a transport bar.
public protocol TransportBarBody {
    /// Converts the body to a menu element.
    @MainActor
    func toMenuElement() -> UIMenuElement?
}
