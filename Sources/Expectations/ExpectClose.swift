//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Testing

/// Expects a value to be equal to another one within some tolerance. Fails if the value is `nil`.
public func expectClose<T>(
    _ value: T?,
    to expectedValue: T,
    within tolerance: T,
    sourceLocation: SourceLocation = #_sourceLocation
) where T: Comparable & SignedNumeric {
    if let value, beClose(within: tolerance)(value, expectedValue) {
        return
    }
    Issue.record(
        "Expected \(expectedValue) (± \(tolerance)) but got \(value.map { "\($0)" } ?? "nil")",
        sourceLocation: sourceLocation
    )
}
