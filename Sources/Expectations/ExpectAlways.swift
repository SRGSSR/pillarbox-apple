//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Testing

/// Expects a condition to be satisfied during some time interval.
nonisolated(nonsending) public func expectAlways(
    _ condition: @autoclosure () -> Bool,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation
) async {
    guard await poll(timeout: interval, until: { !condition() }) else { return }
    Issue.record("Expected condition not always satisfied during \(interval)", sourceLocation: sourceLocation)
}
