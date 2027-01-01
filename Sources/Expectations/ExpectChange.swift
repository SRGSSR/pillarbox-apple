//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import Testing

/// Expects an observable object to publish at least a change.
nonisolated(nonsending) public func expectChange<O>(
    from object: O,
    timeout: Duration = .seconds(20),
    sourceLocation: SourceLocation = #_sourceLocation,
    while executing: () async -> Void = {}
) async where O: ObservableObject {
    await expectSuccess(from: object.objectWillChange.first(), timeout: timeout, sourceLocation: sourceLocation, while: executing)
}
