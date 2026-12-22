//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

/// Waits until a condition is satisfied, returning `false` if this did not happen before the timeout.
func poll(
    timeout: Duration,
    isolation: isolated (any Actor)? = #isolation,
    until condition: () -> Bool
) async -> Bool {
    let clock = ContinuousClock()
    let deadline = clock.now + timeout
    while !condition() {
        guard clock.now < deadline, !Task.isCancelled else { return false }
        try? await clock.sleep(for: .milliseconds(10))
    }
    return true
}
