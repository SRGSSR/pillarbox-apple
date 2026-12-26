//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import UIKit

/// A body for elements not supporting wrapping in info view actions.
public struct InfoViewActionsBodyNotSupported: InfoViewActionsBody {
    @MainActor
    public func toAction(dismissing viewController: UIViewController) -> UIAction {
        // swiftlint:disable:previous missing_docs unavailable_function
        // swiftlint:disable:next fatal_error_message
        fatalError()
    }
}

/// A protocol describing the body of elements wrapped in info view actions.
public protocol InfoViewActionsBody {
    /// Converts the body to an action.
    ///
    /// - Parameter viewController: The view controller to dismiss when triggering the action.
    @MainActor
    func toAction(dismissing viewController: UIViewController) -> UIAction
}
