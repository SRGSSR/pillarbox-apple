//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Foundation

/// Wraps a main actor completion so that it can be called from any thread.
///
/// The completion is called synchronously if already on the main thread.
func onMainThread(_ completion: @escaping @MainActor (Bool) -> Void) -> @Sendable (Bool) -> Void {
    { finished in
        if Thread.isMainThread {
            MainActor.assumeIsolated {
                completion(finished)
            }
        }
        else {
            DispatchQueue.main.async {
                completion(finished)
            }
        }
    }
}
