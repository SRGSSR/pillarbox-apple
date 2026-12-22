//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Foundation
import Testing

/// Expects a publisher to complete successfully.
public func expectSuccess<P>(
    from publisher: P,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher {
    let completion = await completion(of: publisher, timeout: timeout, while: executing)
    expectFinished(completion, sourceLocation: sourceLocation)
}

/// Expects a publisher to complete with a failure, optionally matching some error.
public func expectFailure<P>(
    _ error: (any Error)? = nil,
    from publisher: P,
    timeout: Duration = .seconds(20),
    isolation: isolated (any Actor)? = #isolation,
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where P: Publisher {
    switch await completion(of: publisher, timeout: timeout, while: executing) {
    case let .failure(actualError):
        if let error, error as NSError != actualError as NSError {
            Issue.record("Expected failure with error \(error) but got \(actualError)", sourceLocation: sourceLocation)
        }
    case .finished:
        Issue.record("The publisher incorrectly succeeded", sourceLocation: sourceLocation)
    case nil:
        recordMissingCompletion(sourceLocation: sourceLocation)
    }
}

func expectFinished(_ completion: Subscribers.Completion<some Error>?, sourceLocation: SourceLocation) {
    switch completion {
    case .finished:
        break
    case let .failure(error):
        Issue.record("The publisher incorrectly failed with error \(error)", sourceLocation: sourceLocation)
    case nil:
        recordMissingCompletion(sourceLocation: sourceLocation)
    }
}

private func completion<P>(
    of publisher: P,
    timeout: Duration,
    isolation: isolated (any Actor)? = #isolation,
    while executing: () async -> Void
) async -> Subscribers.Completion<P.Failure>? where P: Publisher {
    let recorder = Recorder(publisher)
    defer {
        recorder.cancel()
    }
    await executing()
    _ = await poll(timeout: timeout) { recorder.completion != nil }
    return recorder.completion
}

private func recordMissingCompletion(sourceLocation: SourceLocation) {
    Issue.record("The publisher never completed", sourceLocation: sourceLocation)
}
