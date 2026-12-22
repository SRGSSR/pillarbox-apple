//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Testing

/// Waits for a publisher to complete successfully with a single output. Throws if not the case.
@discardableResult
public func waitForSingleOutput<P>(
    from publisher: P,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async throws -> P.Output where P: Publisher {
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    await executing()
    _ = await poll(timeout: timeout) { recorder.completion != nil }
    expectFinished(recorder.completion, sourceLocation: sourceLocation)
    let values = recorder.values
    try #require(values.count == 1, "Expected a single output but got \(values)", sourceLocation: sourceLocation)
    return values[0]
}
