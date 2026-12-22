//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Testing

/// Expects a value to be eventually equal to another one.
public func expectEventually<T>(
    _ value: @autoclosure () -> T,
    equals expectedValue: T,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation
) async where T: Equatable {
    guard await !poll(timeout: timeout, until: { value() == expectedValue }) else { return }
    Issue.record("Expected \(expectedValue) but still got \(value()) after \(timeout)", sourceLocation: sourceLocation)
}

/// Expects a condition to be eventually satisfied.
public func expectEventually(
    _ condition: @autoclosure () -> Bool,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation
) async {
    guard await !poll(timeout: timeout, until: condition) else { return }
    Issue.record("Expected condition still not satisfied after \(timeout)", sourceLocation: sourceLocation)
}
