//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Testing

/// Expects a publisher to emit at least a list of expected values.
nonisolated(nonsending) public func expectAtLeastPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    timeout: Duration = .seconds(20),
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
nonisolated(nonsending) public func expectAtLeastEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    timeout: Duration = .seconds(20),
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
nonisolated(nonsending) public func expectOnlyPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    timeout: Duration = .seconds(20),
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
nonisolated(nonsending) public func expectOnlyEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    timeout: Duration = .seconds(20),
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
nonisolated(nonsending) public func expectPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async throws -> Void
) async rethrows where P: Publisher {
    precondition(!values.isEmpty)
    let actualValues = try await collectOutput(from: publisher, during: interval, while: executing)
    expectMatch(actualValues, values, by: satisfy, sourceLocation: sourceLocation)
}

/// Collects values emitted by a publisher during some time interval and matches them against an expected result.
nonisolated(nonsending) public func expectPublished<P, T>(
    values: [T],
    from publisher: P,
    to satisfy: (P.Output, T) -> Bool,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation
) async where P: Publisher {
    await expectPublished(values: values, from: publisher, to: satisfy, during: interval, sourceLocation: sourceLocation) {}
}

/// Collects values emitted by a publisher during some time interval and matches them against an expected result.
nonisolated(nonsending) public func expectEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async throws -> Void
) async rethrows where P: Publisher, P.Output: Equatable {
    try await expectPublished(
        values: values,
        from: publisher,
        to: ==,
        during: interval,
        sourceLocation: sourceLocation,
        while: executing
    )
}

/// Collects values emitted by a publisher during some time interval and matches them against an expected result.
nonisolated(nonsending) public func expectEqualPublished<P>(
    values: [P.Output],
    from publisher: P,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation
) async where P: Publisher, P.Output: Equatable {
    await expectEqualPublished(values: values, from: publisher, during: interval, sourceLocation: sourceLocation) {}
}

/// Expects a publisher to not emit any value during some time interval.
nonisolated(nonsending) public func expectNothingPublished<P>(
    from publisher: P,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async throws -> Void
) async rethrows where P: Publisher {
    let actualValues = try await collectOutput(from: publisher, during: interval, while: executing)
    if !actualValues.isEmpty {
        Issue.record("Expected no values but got \(actualValues)", sourceLocation: sourceLocation)
    }
}

/// Expects a publisher to not emit any value during some time interval.
nonisolated(nonsending) public func expectNothingPublished<P>(
    from publisher: P,
    during interval: Duration,
    sourceLocation: SourceLocation = #_sourceLocation
) async where P: Publisher {
    await expectNothingPublished(from: publisher, during: interval, sourceLocation: sourceLocation) {}
}

/// Collects values emitted by a publisher during some time interval.
nonisolated(nonsending) public func collectOutput<P>(
    from publisher: P,
    during interval: Duration,
    while executing: () async throws -> Void
) async rethrows -> [P.Output] where P: Publisher {
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    try await executing()
    try? await Task.sleep(for: interval)
    return recorder.values
}

/// Collects values emitted by a publisher during some time interval.
nonisolated(nonsending) public func collectOutput<P>(
    from publisher: P,
    during interval: Duration
) async -> [P.Output] where P: Publisher {
    await collectOutput(from: publisher, during: interval) {}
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
