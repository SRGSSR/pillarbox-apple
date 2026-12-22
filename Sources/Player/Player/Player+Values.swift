//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine

public extension Player {
    /// Returns an asynchronous sequence of the values found at a specific player properties path.
    ///
    /// - Parameter keyPath: The key path to extract.
    /// - Returns: A sequence that delivers the current value first, then each new value without duplicates.
    ///
    /// Use this method to observe ``Player/propertiesPublisher`` from asynchronous code:
    ///
    /// ```swift
    /// for await playbackState in player.values(at: \.playbackState) {
    ///     // ...
    /// }
    /// ```
    ///
    /// The sequence never ends on its own. Iterate over it from a task that you cancel when updates are not needed
    /// anymore, for example with the SwiftUI `task(priority:_:)` modifier.
    func values<T>(at keyPath: KeyPath<PlayerProperties, T>) -> Combine.AsyncPublisher<AnyPublisher<T, Never>> where T: Equatable {
        propertiesPublisher.slice(at: keyPath).values
    }
}
