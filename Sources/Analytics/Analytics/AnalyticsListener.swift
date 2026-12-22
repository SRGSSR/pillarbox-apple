//
//  Copyright (c) SRG SSR. All rights reserved.
//
//  License information is available from the LICENSE file.
//

import Combine
import ComScore
import Foundation
import os
import TCServerSide

/// A listener for analytics hits.
///
/// The listener must be started first and provides two methods with which comScore, respectively Commanders Act
/// hits can be captured.
///
/// Note that `AnalyticsListener` is a development-oriented tool (for example, unit testing) which must never be used directly
/// in production code.
public enum AnalyticsListener {
    private static let sessionIdentifierKey = "listener_session_id"
    private static let sessionIdentifier = OSAllocatedUnfairLock<String?>(initialState: nil)

    /// Starts the listener.
    ///
    /// - Parameter completion: A completion called when the listener has been started.
    public static func start(completion: @escaping () -> Void) {
        ComScoreHitInterceptor.start(completion: completion)
    }

    /// Captures comScore hits.
    ///
    /// - Parameter perform: A closure to be executed within the capture session. The session provides a publisher
    ///   which emits the associated hits.
    public static func captureComScoreHits(perform: (AnyPublisher<ComScoreHit, Never>) -> Void) {
        captureHits(perform: perform) { identifier in
            ComScoreHitInterceptor.publisher(for: identifier)
        }
    }

    /// Captures Commanders Act hits.
    ///
    /// - Parameter perform: A closure to be executed within the capture session. The session provides a publisher
    ///   which emits the associated hits.
    public static func captureCommandersActHits(perform: (AnyPublisher<CommandersActHit, Never>) -> Void) {
        captureHits(perform: perform) { identifier in
            CommandersActHitInterceptor.publisher(for: identifier)
        }
    }

    private static func captureHits<P>(perform: (P) -> Void, using publisher: (String) -> P) where P: Publisher, P.Failure == Never {
        let identifier = beginCapture()
        defer {
            endCapture()
        }
        perform(publisher(identifier))
    }

    private static func beginCapture() -> String {
        assert(sessionIdentifier.withLock(\.self) == nil, "Multiple captures are not supported")

        let identifier = UUID().uuidString
        sessionIdentifier.withLock { $0 = identifier }
        return identifier
    }

    private static func endCapture() {
        sessionIdentifier.withLock { $0 = nil }
    }

    static func capture(_ configuration: SCORStreamingConfiguration) {
        guard let sessionIdentifier = sessionIdentifier.withLock(\.self) else { return }
        configuration.setLabelWithName(sessionIdentifierKey, value: sessionIdentifier)
    }

    static func capture(_ event: TCEvent) {
        guard let sessionIdentifier = sessionIdentifier.withLock(\.self) else { return }
        event.addNonBlankAdditionalProperty(sessionIdentifierKey, withStringValue: sessionIdentifier)
    }
}

extension AnalyticsListener {
    static func captureComScoreHits(
        isolation: isolated (any Actor)? = #isolation,
        perform: (AnyPublisher<ComScoreHit, Never>) async -> Void
    ) async {
        await captureHits(perform: perform) { identifier in
            ComScoreHitInterceptor.publisher(for: identifier)
        }
    }

    static func captureCommandersActHits(
        isolation: isolated (any Actor)? = #isolation,
        perform: (AnyPublisher<CommandersActHit, Never>) async -> Void
    ) async {
        await captureHits(perform: perform) { identifier in
            CommandersActHitInterceptor.publisher(for: identifier)
        }
    }

    private static func captureHits<P>(
        isolation: isolated (any Actor)? = #isolation,
        perform: (P) async -> Void,
        using publisher: (String) -> P
    ) async where P: Publisher, P.Failure == Never {
        let identifier = beginCapture()
        defer {
            endCapture()
        }
        await perform(publisher(identifier))
    }
}
