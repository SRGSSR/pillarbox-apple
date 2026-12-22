//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SwiftUI

/// A content tab.
public struct Tab<Content> where Content: View {
    let title: String
    let identifier: String
    let content: Content

    /// Creates a tab.
    ///
    /// - Parameters:
    ///   - title: The tab title.
    ///   - identifier: A unique tab identifier. If omitted, `title` is used instead.
    ///   - content: The tab content.
    ///
    /// For optimal behavior you should ensure that each tab is assigned a unique stable identifier.
    @_disfavoredOverload
    public init<S>(_ title: S, identifier: String? = nil, @ContentBuilder _ content: () -> Content) where S: StringProtocol {
        self.title = String(title)
        self.identifier = identifier ?? String(title)
        self.content = content()
    }

    /// Creates a tab.
    ///
    /// - Parameters:
    ///   - title: The tab title.
    ///   - identifier: A unique tab identifier. If omitted, `title` is used instead.
    ///   - content: The tab content.
    ///
    /// For optimal behavior you should ensure that each tab is assigned a unique stable identifier.
    @_disfavoredOverload
    public init(_ title: LocalizedStringResource, identifier: String? = nil, @ContentBuilder _ content: () -> Content) {
        self.init(String(localized: title), identifier: identifier, content)
    }
}

// MARK: Info view tabs embedding

extension Tab: InfoViewTabsElement {
    @MainActor
    // swiftlint:disable:next attributes missing_docs
    public func viewController(reusing viewControllers: [UIViewController]) -> UIViewController {
        let viewController = viewControllers.first { $0.restorationIdentifier == identifier }
        let hostingController = hostingController(reusing: viewController)
        hostingController.title = title
        hostingController.restorationIdentifier = identifier
        return hostingController
    }

    @MainActor
    private func hostingController(reusing viewController: UIViewController?) -> UIHostingController<Content> {
        if let hostController = viewController as? UIHostingController<Content> {
            hostController.rootView = content
            return hostController
        }
        else if #available(iOS 16.4, tvOS 16.4, *) {
            let controller = UIHostingController(rootView: content)
            controller.safeAreaRegions = []
            return controller
        }
        else {
            return UIHostingController(rootView: content, ignoreSafeArea: true)
        }
    }
}
