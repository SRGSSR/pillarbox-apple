//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Testing

/// Expects a publisher to emit at least a list of expected values.
public func expectAtLeastPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher, P.Failure == Never {
    precondition(!values.isEmpty)
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    await executing()
    _ = await poll(timeout: timeout) {
        recorder.values.count >= values.count || recorder.completion != nil
    }
    expectMatch(Array(recorder.values.prefix(values.count)), values, by: satisfy, sourceLocation: sourceLocation)
}

/// Expects a publisher to emit at least a list of expected values.
public func expectAtLeastEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher, P.Failure == Never, P.Output: Equatable {
    await expectAtLeastPublished(
        values: values,
        from: publisher,
        to: ==,
        timeout: timeout,
        sourceLocation: sourceLocation,
        while: executing
    )
}

/// Expects a publisher to emit only a list of expected values before completing successfully.
public func expectOnlyPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher {
    precondition(!values.isEmpty)
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    await executing()
    _ = await poll(timeout: timeout) { recorder.completion != nil }
    expectFinished(recorder.completion, sourceLocation: sourceLocation)
    expectMatch(recorder.values, values, by: satisfy, sourceLocation: sourceLocation)
}

/// Expects a publisher to emit only a list of expected values before completing successfully.
public func expectOnlyEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher, P.Output: Equatable {
    await expectOnlyPublished(
        values: values,
        from: publisher,
        to: ==,
        timeout: timeout,
        sourceLocation: sourceLocation,
        while: executing
    )
}

/// Collects values emitted by a publisher during some time interval and matches them against an expected result.
public func expectPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    during interval: Duration,
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher {
    precondition(!values.isEmpty)
    let actualValues = await collectOutput(from: publisher, during: interval, while: executing)
    expectMatch(actualValues, values, by: satisfy, sourceLocation: sourceLocation)
}

/// Collects values emitted by a publisher during some time interval and matches them against an expected result.
public func expectEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    during interval: Duration,
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher, P.Output: Equatable {
    await expectPublished(
        values: values,
        from: publisher,
        to: ==,
        during: interval,
        sourceLocation: sourceLocation,
        while: executing
    )
}

/// Expects a publisher to not emit any value during some time interval.
public func expectNothingPublished<P>(
    from publisher: P,
    during interval: Duration,
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher {
    let actualValues = await collectOutput(from: publisher, during: interval, while: executing)
    if !actualValues.isEmpty {
        Issue.record("Expected no values but got \(actualValues)", sourceLocation: sourceLocation)
    }
}

/// Collects values emitted by a publisher during some time interval.
public func collectOutput<P>(
    from publisher: P,
    during interval: Duration,
    isolation: isolated (any Actor)? = #isolation,
    while executing: () async -> Void = {}
) async -> [P.Output] where P: Publisher {
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    await executing()
    try? await Task.sleep(for: interval)
    return recorder.values
}

private func expectMatch<T, U>(
    _ actualValues: [T],
    _ expectedValues: [U],
    by satisfy: (T, U) -> Bool,
    sourceLocation: SourceLocation
) {
    guard actualValues.count != expectedValues.count || !zip(actualValues, expectedValues).allSatisfy(satisfy) else {
        return
    }
    Issue.record("Expected \(expectedValues) but got \(actualValues)", sourceLocation: sourceLocation)
}
