//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import SwiftUI

public extension Binding {
    /// Creates a binding to an object key path.
    ///
    /// - Parameters:
    ///   - object: The object to bind to.
    ///   - keyPath: The key path to bind to.
    init<T>(_ object: T, at keyPath: ReferenceWritableKeyPath<T, Value>) {
        // SwiftUI reads and writes bindings on the main thread. The object and key path are never accessed concurrently
        // as a result of this initializer.
        nonisolated(unsafe) let object = object
        nonisolated(unsafe) let keyPath = keyPath
        self.init(
            get: { object[keyPath: keyPath] },
            set: { object[keyPath: keyPath] = $0 }
        )
    }
}
